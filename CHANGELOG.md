# Changelog

## 0.1.0 (2026-12-31)


### Features

* **prune:** add DirFd streaming deleter, parallel worker pool, and CLI --yes ([aa72685](https://github.com/2wheeh/bloodbank/commit/aa72685589cb6cfc784375b49a63cb1c477812ae))
* **scan,cli:** add 6-type build scanner and incur-style non-interactive CLI ([4624865](https://github.com/2wheeh/bloodbank/commit/462486527231b8c96086c52dc3fb052cdf5a6374))
* **tui:** implement live parallel-pruning TUI demo and pixel blood bag ([3ba3fa0](https://github.com/2wheeh/bloodbank/commit/3ba3fa0cf56d4ad95a52147dc04703adc807a817))
* **worktree:** integrate git worktree discovery, safety classification, and removal ([f03d4ca](https://github.com/2wheeh/bloodbank/commit/f03d4ca58f8a1b7da21b5fcf7862e622f9cc08fd))


### Bug Fixes

* **prune:** enable .gradle Tier 1, harden DirFd containment, and prune dead preview mode ([b4f31fd](https://github.com/2wheeh/bloodbank/commit/b4f31fd7ec93d669b4ca49e51bf4ba1e10b31396))
* **scan,cli:** address dual-review findings and adopt clean FSD layout ([4cbbe21](https://github.com/2wheeh/bloodbank/commit/4cbbe21d6c8a6fa492350d959d85ac196df9a578))
* **tui:** address dual-review safety, overflow, and input findings ([0082ec5](https://github.com/2wheeh/bloodbank/commit/0082ec5b27eb932dfb0d02dc7e8f9c1e6dfa85ad))
* **ui:** replace red cross on blood bag label with crimson drop ([#13](https://github.com/2wheeh/bloodbank/issues/13)) ([f0466f2](https://github.com/2wheeh/bloodbank/commit/f0466f2c5f8121621532fe37a70786355d1586e4))
* **worktree:** harden git config/index/secret checks and parent-child accounting ([542529f](https://github.com/2wheeh/bloodbank/commit/542529f5475577ff4aa9f3225dc2e5ce4daa1c8f))


### Performance Improvements

* **scan:** parallelize discovery, sizing, and worktree inspection ([#10](https://github.com/2wheeh/bloodbank/issues/10)) ([0d373d5](https://github.com/2wheeh/bloodbank/commit/0d373d54cba560e9c1dc69dc0cfacb406374be3e))
