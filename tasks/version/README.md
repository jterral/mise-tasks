# Version Tasks

Tasks for computing project versions from git: [CalVer](https://calver.org/)
from git tags, or [SemVer](https://semver.org/) with
[GitVersion](https://gitversion.net/).

## Requirements

- Git must be installed and available in PATH
- Tasks must run inside a git repository
- For `version:semver` only:
  - GitVersion 7 must be installed and available in PATH
  - A `GitVersion.yml` using the v7 configuration format, if any. Migrate a v6
    file with `gitversion config migrate --in-place`

## Available Tasks

- `version:check-prerequisites` - Verify that git is available and the current directory is a git repository
- `version:check-gitversion` - Verify that the GitVersion CLI is available
- `version:calver` - Get the current version in CalVer format (`YY.WW.N`)
- `version:semver` - Get the current SemVer version computed by GitVersion

For `version:calver`, `YY` is the two-digit ISO year, `WW` the ISO week number
without leading zero and `N` the highest existing numeric patch among the tags
matching `YY.WW.*`, plus one (tags with a non-numeric patch are ignored), so a
deleted tag never causes a collision. The first version of a week is
`YY.WW.0`, e.g. `27.1.0` for the first week of 2027. The ISO year can differ from the calendar year around January 1st: on
2027-01-01, which belongs to ISO week 53 of 2026, the version is `26.53.N`.

## Including in Your Project

To include these tasks in your project, add the following to your `mise.toml`
(the `gitversion` tool is only needed for `version:semver`):

```toml
[tools]
gitversion = "7.0"

[task_config]
includes = [
    "git::https://github.com/jterral/mise-tasks.git//tasks/version?ref=v4.0.0",
]
```

## Usage

When imported via the main repository:

```bash
mise task run version:calver
mise task run version:semver
```
