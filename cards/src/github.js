/** GitHub の GraphQL API から、カードに使う数字を取ってくる。 */

const ENDPOINT = 'https://api.github.com/graphql';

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
      }
    }
  }
`;

const REPOSITORIES_QUERY = `
  query ($login: String!, $after: String) {
    user(login: $login) {
      repositories(first: 100, after: $after, ownerAffiliations: OWNER, isFork: false) {
        pageInfo { hasNextPage endCursor }
        nodes {
          name
          stargazerCount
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

const fetchCommits = async (token, login, years) => {
  const counts = await Promise.all(
    years.map(async (year) => {
      const user = await request(token, COMMITS_QUERY, {
        login,
        from: `${year}-01-01T00:00:00Z`,
        to: `${year}-12-31T23:59:59Z`,
      });
      const collection = user.contributionsCollection;

      return (
        integer(collection.totalCommitContributions, 'totalCommitContributions') +
        integer(collection.restrictedContributionsCount, 'restrictedContributionsCount')
      );
    }),
  );

  return counts.reduce((sum, count) => sum + count, 0);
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
 *
 * 非公開のリポジトリは、トークンがそのリポジトリを読めるときだけ、入る。
 */
export const fetchProfile = async (token, login, now = new Date()) => {
  const overview = await request(token, OVERVIEW_QUERY, { login });
  const createdAt = new Date(overview.createdAt);

  if (Number.isNaN(createdAt.getTime())) {
    throw new TypeError('GitHub API の応答の createdAt が、日付ではない');
  }

  const [commits, repositories] = await Promise.all([
    fetchCommits(token, login, overview.contributionsCollection.contributionYears),
    fetchRepositories(token, login),
  ]);

  return {
    commits,
    pullRequests: integer(overview.pullRequests.totalCount, 'pullRequests'),
    issues: integer(overview.issues.totalCount, 'issues'),
    followers: integer(overview.followers.totalCount, 'followers'),
    accountMonths: monthsBetween(createdAt, now),
    repositories,
  };
};
