/** GitHub の GraphQL API から、カードに使う数字を取ってくる。 */

const ENDPOINT = 'https://api.github.com/graphql';

/** 草に載せる週の数。 */
const CALENDAR_WEEKS = 53;

/** 言語の色が設定されていないときに使う色。 */
const FALLBACK_COLOR = '#8b949e';

const OVERVIEW_QUERY = `
  query ($login: String!) {
    user(login: $login) {
      createdAt
      followers { totalCount }
      pullRequests { totalCount }
      issues { totalCount }
      contributionsCollection { contributionYears }
    }
  }
`;

const COMMITS_QUERY = `
  query ($login: String!, $from: DateTime!, $to: DateTime!) {
    user(login: $login) {
      contributionsCollection(from: $from, to: $to) {
        totalCommitContributions
        restrictedContributionsCount
        contributionCalendar {
          weeks { contributionDays { date weekday contributionCount } }
        }
      }
    }
  }
`;

const REPOSITORIES_QUERY = `
  query ($login: String!, $after: String) {
    user(login: $login) {
      repositories(
        first: 100
        after: $after
        ownerAffiliations: OWNER
        isFork: false
        orderBy: { field: PUSHED_AT, direction: DESC }
      ) {
        pageInfo { hasNextPage endCursor }
        nodes {
          name
          description
          isPrivate
          pushedAt
          stargazerCount
          primaryLanguage { name color }
          languages(first: 20, orderBy: { field: SIZE, direction: DESC }) {
            edges { size node { name color } }
          }
        }
      }
    }
  }
`;

const request = async (token, query, variables) => {
  const response = await fetch(ENDPOINT, {
    method: 'POST',
    headers: {
      Authorization: `bearer ${token}`,
      'Content-Type': 'application/json',
      'User-Agent': 'profile-cards',
    },
    body: JSON.stringify({ query, variables }),
  });

  if (!response.ok) {
    throw new Error(`GitHub API が ${response.status} を返した`);
  }

  const body = await response.json();

  if (Array.isArray(body.errors) && body.errors.length > 0) {
    throw new Error(`GitHub API がエラーを返した: ${body.errors.map((error) => error.message).join(', ')}`);
  }

  if (body.data?.user === undefined || body.data.user === null) {
    throw new Error('GitHub API の応答に、アカウントの情報がない');
  }

  return body.data.user;
};

/** 整数であることを確かめて返す。整数でなければ、エラーにする。 */
const integer = (value, name) => {
  if (!Number.isSafeInteger(value)) {
    throw new TypeError(`GitHub API の応答の ${name} が、整数ではない`);
  }

  return value;
};

/** 年ごとの応答から、日ごとの活動の数を取り出す。 */
const calendarDays = (collection) =>
  collection.contributionCalendar.weeks.flatMap((week) =>
    week.contributionDays.map((day) => ({
      date: day.date,
      weekday: integer(day.weekday, 'weekday'),
      count: integer(day.contributionCount, 'contributionCount'),
    })),
  );

/**
 * 日ごとの活動の数を、古い順に並べ、today より先の日を除く。
 *
 * 年の境目の週は、2つの年の応答に重なって入ることがあるので、同じ日は1つにまとめる。
 */
export const mergeDays = (days, today) => {
  const byDate = new Map(days.map((day) => [day.date, day]));

  return [...byDate.values()]
    .filter((day) => day.date <= today)
    .toSorted((first, second) => first.date.localeCompare(second.date));
};

/**
 * 草に載せる日を取り出す。今週を含めて weeks 週分で、日曜から始まる。
 */
export const lastWeeks = (days, weeks) => {
  const last = days.at(-1);

  if (last === undefined) {
    return [];
  }

  return days.slice(-((weeks - 1) * 7 + last.weekday + 1));
};

const fetchYears = async (token, login, years) => {
  const results = await Promise.all(
    years.map(async (year) => {
      const user = await request(token, COMMITS_QUERY, {
        login,
        from: `${year}-01-01T00:00:00Z`,
        to: `${year}-12-31T23:59:59Z`,
      });
      const collection = user.contributionsCollection;

      return {
        commits:
          integer(collection.totalCommitContributions, 'totalCommitContributions') +
          integer(collection.restrictedContributionsCount, 'restrictedContributionsCount'),
        days: calendarDays(collection),
      };
    }),
  );

  return {
    commits: results.reduce((sum, result) => sum + result.commits, 0),
    days: results.flatMap((result) => result.days),
  };
};

const fetchRepositories = async (token, login) => {
  const repositories = [];
  let after = null;

  for (;;) {
    const user = await request(token, REPOSITORIES_QUERY, { login, after });
    const page = user.repositories;

    for (const node of page.nodes) {
      repositories.push({
        name: node.name,
        description: node.description ?? '',
        visibility: node.isPrivate ? 'private' : 'public',
        pushedOn: typeof node.pushedAt === 'string' ? node.pushedAt.slice(0, 10) : '',
        language: node.primaryLanguage?.name ?? '',
        languageColor: node.primaryLanguage?.color ?? FALLBACK_COLOR,
        stars: integer(node.stargazerCount, 'stargazerCount'),
        languages: node.languages.edges.map((edge) => ({
          name: edge.node.name,
          color: edge.node.color ?? FALLBACK_COLOR,
          size: integer(edge.size, 'size'),
        })),
      });
    }

    if (!page.pageInfo.hasNextPage) {
      return repositories;
    }

    after = page.pageInfo.endCursor;
  }
};

/**
 * 日付 from から to までの、満の月数を返す。
 */
export const monthsBetween = (from, to) => {
  const months = (to.getUTCFullYear() - from.getUTCFullYear()) * 12 + (to.getUTCMonth() - from.getUTCMonth());

  return to.getUTCDate() < from.getUTCDate() ? months - 1 : months;
};

/**
 * アカウントの数字を取ってくる。集計は Lisp で行うので、ここでは、取ってきた形のまま返す。
 * リポジトリは、最後に更新した日の新しい順に並ぶ。
 *
 * 非公開のリポジトリは、トークンがそのリポジトリを読めるときだけ、入る。
 */
export const fetchProfile = async (token, login, now = new Date()) => {
  const overview = await request(token, OVERVIEW_QUERY, { login });
  const createdAt = new Date(overview.createdAt);

  if (Number.isNaN(createdAt.getTime())) {
    throw new TypeError('GitHub API の応答の createdAt が、日付ではない');
  }

  const [years, repositories] = await Promise.all([
    fetchYears(token, login, overview.contributionsCollection.contributionYears),
    fetchRepositories(token, login),
  ]);

  const days = mergeDays(years.days, now.toISOString().slice(0, 10));

  return {
    commits: years.commits,
    pullRequests: integer(overview.pullRequests.totalCount, 'pullRequests'),
    issues: integer(overview.issues.totalCount, 'issues'),
    followers: integer(overview.followers.totalCount, 'followers'),
    accountMonths: monthsBetween(createdAt, now),
    dailyCounts: days.map((day) => day.count),
    calendar: lastWeeks(days, CALENDAR_WEEKS),
    repositories,
  };
};
