# Changelog

## [0.28.1](https://github.com/polinom-io/px-workflows-public/compare/v0.28.0...v0.28.1) (2026-12-31)


### Performance Improvements

* **repo-checks:** stop installing zsh for the lint script ([#131](https://github.com/polinom-io/px-workflows-public/issues/131)) ([38874fe](https://github.com/polinom-io/px-workflows-public/commit/38874fe44abdeb18dac95c914b24ed1bb574ff61))

## [0.28.0](https://github.com/polinom-io/px-workflows-public/compare/v0.27.0...v0.28.0) (2026-12-28)


### Features

* **repo-checks:** allow running on ubuntu-slim ([#126](https://github.com/polinom-io/px-workflows-public/issues/126)) ([37e3393](https://github.com/polinom-io/px-workflows-public/commit/37e3393b9244d4396737d6389871b20a68e0c092))

## [0.27.0](https://github.com/polinom-io/px-workflows-public/compare/v0.26.1...v0.27.0) (2026-12-27)


### Features

* **repo-checks:** add ios signing and lint script inputs ([#123](https://github.com/polinom-io/px-workflows-public/issues/123)) ([e9ffb55](https://github.com/polinom-io/px-workflows-public/commit/e9ffb55929ca64c0b7e2751bfc231a46ca49e6f3))

## [0.26.1](https://github.com/polinom-io/px-workflows-public/compare/v0.26.0...v0.26.1) (2026-12-26)


### Bug Fixes

* **release-please:** run release-please-action on node 24 ([#119](https://github.com/polinom-io/px-workflows-public/issues/119)) ([31e5951](https://github.com/polinom-io/px-workflows-public/commit/31e59513d24563e2493c5d5f65786b7d253898a3))

## [0.26.0](https://github.com/polinom-io/px-workflows-public/compare/v0.25.0...v0.26.0) (2026-12-26)


### Features

* **pr-standard:** detect claude.ai session links in public repos ([#117](https://github.com/polinom-io/px-workflows-public/issues/117)) ([359742b](https://github.com/polinom-io/px-workflows-public/commit/359742bc54905ed2485e8c8b314cd3223bcca155))

## [0.25.0](https://github.com/polinom-io/px-workflows-public/compare/v0.24.0...v0.25.0) (2026-12-26)


### Features

* **repo-checks:** run the short checks in one job ([#114](https://github.com/polinom-io/px-workflows-public/issues/114)) ([c180c88](https://github.com/polinom-io/px-workflows-public/commit/c180c888495f65049e4071cd7669367c6b2beb80))

## [0.24.0](https://github.com/polinom-io/px-workflows-public/compare/v0.23.0...v0.24.0) (2026-12-26)


### Features

* **ci-swift:** apply paths on pushes to main ([#113](https://github.com/polinom-io/px-workflows-public/issues/113)) ([bc5de99](https://github.com/polinom-io/px-workflows-public/commit/bc5de99666c6d86b0c8a676632bcab5e6675179f))
* **pr-standard:** reject the shared admin account and web-UI merges ([#108](https://github.com/polinom-io/px-workflows-public/issues/108)) ([3946a2e](https://github.com/polinom-io/px-workflows-public/commit/3946a2ec39d0c5f75dfd465558f8d5b906634418))


### Bug Fixes

* **docs-numbering:** accept 0 as the first section ([#112](https://github.com/polinom-io/px-workflows-public/issues/112)) ([d69c181](https://github.com/polinom-io/px-workflows-public/commit/d69c1815e39627900e114e6c31c4c9cadad0148f))

## [0.23.0](https://github.com/polinom-io/px-workflows-public/compare/v0.22.0...v0.23.0) (2026-12-23)


### Features

* **mermaid:** add mermaid-check to render Mermaid blocks in Markdown ([#104](https://github.com/polinom-io/px-workflows-public/issues/104)) ([017bfa3](https://github.com/polinom-io/px-workflows-public/commit/017bfa3e1331beade28277f0dce717d12a65061a))

## [0.22.0](https://github.com/polinom-io/px-workflows-public/compare/v0.21.0...v0.22.0) (2026-12-23)


### Features

* **ios-signing:** read the Xcode 27 project.xcproj format ([#101](https://github.com/polinom-io/px-workflows-public/issues/101)) ([d59c7c7](https://github.com/polinom-io/px-workflows-public/commit/d59c7c7b5d7c64269bb4a00f54b7e113f4371c96))

## [0.21.0](https://github.com/polinom-io/px-workflows-public/compare/v0.20.1...v0.21.0) (2026-12-17)


### Features

* **ios-signing:** require signed targets to reach Signing.xcconfig ([#97](https://github.com/polinom-io/px-workflows-public/issues/97)) ([6c79f8d](https://github.com/polinom-io/px-workflows-public/commit/6c79f8d1096a8b684762eb41ca125d653e9df698))

## [0.20.1](https://github.com/polinom-io/px-workflows-public/compare/v0.20.0...v0.20.1) (2026-12-17)


### Bug Fixes

* **ios-signing:** fail on a project-level team unless allowed ([#95](https://github.com/polinom-io/px-workflows-public/issues/95)) ([0498e29](https://github.com/polinom-io/px-workflows-public/commit/0498e2991f48ffe1e0bd0dcdf899c38aff9298bc))

## [0.20.0](https://github.com/polinom-io/px-workflows-public/compare/v0.19.0...v0.20.0) (2026-12-17)


### ⚠ BREAKING CHANGES

* **ci-swift:** run macOS on pull requests only with a label ([#92](https://github.com/polinom-io/px-workflows-public/issues/92))

### Features

* **ci-swift:** run macOS on pull requests only with a label ([#92](https://github.com/polinom-io/px-workflows-public/issues/92)) ([3eca756](https://github.com/polinom-io/px-workflows-public/commit/3eca7569c7221c82fa3304cb2e2b26c634e65698))
* **ios-signing:** add a signing guard for iOS projects ([#91](https://github.com/polinom-io/px-workflows-public/issues/91)) ([77c4a98](https://github.com/polinom-io/px-workflows-public/commit/77c4a981b705610421de8213e0d550ba9f6ac6e5))


### Bug Fixes

* **security:** fail on malicious, unscored high and empty lockfiles ([#89](https://github.com/polinom-io/px-workflows-public/issues/89)) ([066f603](https://github.com/polinom-io/px-workflows-public/commit/066f603283990aa21d976691a604c62bf05cdde3))

## [0.19.0](https://github.com/polinom-io/px-workflows-public/compare/v0.18.1...v0.19.0) (2026-12-15)


### Features

* **ci-flutter:** skip draft pull requests ([#84](https://github.com/polinom-io/px-workflows-public/issues/84)) ([eedbdf4](https://github.com/polinom-io/px-workflows-public/commit/eedbdf4a0c460b03701dedf45858ec6e12c0a669))
* **ci:** skip checks on release-please pull requests ([#86](https://github.com/polinom-io/px-workflows-public/issues/86)) ([e693cc3](https://github.com/polinom-io/px-workflows-public/commit/e693cc3d309a3d8ab158bdadd234a6c69848ce47))
* **release-please:** run on ubuntu-slim by default ([#85](https://github.com/polinom-io/px-workflows-public/issues/85)) ([a3caea4](https://github.com/polinom-io/px-workflows-public/commit/a3caea41313209e0a01cf5d1a1dec6d0e5268185))

## [0.18.1](https://github.com/polinom-io/px-workflows-public/compare/v0.18.0...v0.18.1) (2026-12-13)


### Bug Fixes

* **ci:** cancel superseded runs only on a new commit ([#81](https://github.com/polinom-io/px-workflows-public/issues/81)) ([e5aa8c4](https://github.com/polinom-io/px-workflows-public/commit/e5aa8c4181df6e31263a64473ee61ef33dcb411b))

## [0.18.0](https://github.com/polinom-io/px-workflows-public/compare/v0.17.0...v0.18.0) (2026-12-13)


### Features

* **ci:** cancel superseded pull request runs ([#80](https://github.com/polinom-io/px-workflows-public/issues/80)) ([0a27d1a](https://github.com/polinom-io/px-workflows-public/commit/0a27d1aab18a16daf45d4dfa34915d0643a8e113))
* **timeouts:** cap every job near its real duration ([#79](https://github.com/polinom-io/px-workflows-public/issues/79)) ([5e866dd](https://github.com/polinom-io/px-workflows-public/commit/5e866dd9c540b49faf83e0408022a832f5714a1c))
* **tree-tested:** skip repeat quality runs on an unchanged tree ([#77](https://github.com/polinom-io/px-workflows-public/issues/77)) ([3f54713](https://github.com/polinom-io/px-workflows-public/commit/3f54713bafd3d42b57a9f20bfb9fbfdf07b925ae))

## [0.17.0](https://github.com/polinom-io/px-workflows-public/compare/v0.16.0...v0.17.0) (2026-12-13)


### ⚠ BREAKING CHANGES

* **security:** scan the full history on pull requests ([#75](https://github.com/polinom-io/px-workflows-public/issues/75))
* **security:** run secret and dependency scans in one job ([#74](https://github.com/polinom-io/px-workflows-public/issues/74))

### Features

* **runners:** run tool-only jobs on ubuntu-slim ([#73](https://github.com/polinom-io/px-workflows-public/issues/73)) ([9bea94f](https://github.com/polinom-io/px-workflows-public/commit/9bea94fa9341f4726319c3851bb5ad7e666b8360))
* **security:** run secret and dependency scans in one job ([#74](https://github.com/polinom-io/px-workflows-public/issues/74)) ([228b7a3](https://github.com/polinom-io/px-workflows-public/commit/228b7a3f1d08b5822b4c5d368814438026550c02))
* **security:** scan the full history on pull requests ([#75](https://github.com/polinom-io/px-workflows-public/issues/75)) ([34f12b5](https://github.com/polinom-io/px-workflows-public/commit/34f12b51a54658d6d641031d941664d8f9f230ff))

## [0.16.0](https://github.com/polinom-io/px-workflows-public/compare/v0.15.0...v0.16.0) (2026-12-11)


### Features

* **runners:** pin runner images by version ([#66](https://github.com/polinom-io/px-workflows-public/issues/66)) ([9b5222a](https://github.com/polinom-io/px-workflows-public/commit/9b5222a4f92fc1f1a1056818e47d2d52b2094195))

## [0.15.0](https://github.com/polinom-io/px-workflows-public/compare/v0.14.0...v0.15.0) (2026-12-11)


### Features

* **ci-flutter:** add reusable Flutter CI workflow ([#62](https://github.com/polinom-io/px-workflows-public/issues/62)) ([ffb5b8f](https://github.com/polinom-io/px-workflows-public/commit/ffb5b8f2d832abe42d3f800252401cee44b76b43))

## [0.14.0](https://github.com/polinom-io/px-workflows-public/compare/v0.13.0...v0.14.0) (2026-12-10)


### Features

* **docs-numbering:** add reusable section numbering check ([#56](https://github.com/polinom-io/px-workflows-public/issues/56)) ([f990fd5](https://github.com/polinom-io/px-workflows-public/commit/f990fd5ee08d7a0eff359c668abdd1db6e067f06))
* **pr-standard:** publish the PR standard rules as one versioned file ([#60](https://github.com/polinom-io/px-workflows-public/issues/60)) ([7caabfc](https://github.com/polinom-io/px-workflows-public/commit/7caabfc96d338afb831664ec95f71f9c3bf84b07))
* **schemas:** add agent action log event schema ([#57](https://github.com/polinom-io/px-workflows-public/issues/57)) ([0817886](https://github.com/polinom-io/px-workflows-public/commit/081788621a412a4283fe738d671131662d24bf1d))

## [0.13.0](https://github.com/polinom-io/px-workflows-public/compare/v0.12.0...v0.13.0) (2026-12-10)


### Features

* **agent-gate:** add reusable trust gate for agent workflows ([#52](https://github.com/polinom-io/px-workflows-public/issues/52)) ([7eddd65](https://github.com/polinom-io/px-workflows-public/commit/7eddd657798afb096dad7f0e25909fc731c130f0))


### Bug Fixes

* **security:** replace gitleaks with betterleaks ([#50](https://github.com/polinom-io/px-workflows-public/issues/50)) ([56c51bd](https://github.com/polinom-io/px-workflows-public/commit/56c51bdaf6acbbfabed43f4b2fdbef30e5f7371b))
* **security:** scan only pull request commits with gitleaks ([#49](https://github.com/polinom-io/px-workflows-public/issues/49)) ([30ff4a6](https://github.com/polinom-io/px-workflows-public/commit/30ff4a683afca79bc79fb96f0dd1ceda7145bcc2))

## [0.12.0](https://github.com/polinom-io/px-workflows-public/compare/v0.11.0...v0.12.0) (2026-12-09)


### Features

* **lockfiles:** add lockfile coverage check and schema ([#44](https://github.com/polinom-io/px-workflows-public/issues/44)) ([8f732ff](https://github.com/polinom-io/px-workflows-public/commit/8f732ff5adeeddb1bd1f59544c925156036e3ce5))

## [0.11.0](https://github.com/polinom-io/px-workflows-public/compare/v0.10.1...v0.11.0) (2026-12-07)


### Features

* **gate:** add reusable ci / gate workflow ([#42](https://github.com/polinom-io/px-workflows-public/issues/42)) ([04f5c71](https://github.com/polinom-io/px-workflows-public/commit/04f5c7109f3ece815dc663cd5d2f6bcc99193dc2))

## [0.10.1](https://github.com/polinom-io/px-workflows-public/compare/v0.10.0...v0.10.1) (2026-12-07)


### Miscellaneous Chores

* release 0.10.1 ([#40](https://github.com/polinom-io/px-workflows-public/issues/40)) ([a2e389a](https://github.com/polinom-io/px-workflows-public/commit/a2e389a09304a61175412966dcba49f0759ffc80))

## [0.10.0](https://github.com/polinom-io/px-workflows-public/compare/v0.9.0...v0.10.0) (2026-12-02)


### Features

* **publish-node:** authenticate install to github packages ([#36](https://github.com/polinom-io/px-workflows-public/issues/36)) ([96314b5](https://github.com/polinom-io/px-workflows-public/commit/96314b53980462cc7d3d3d305dae400e95391a46))

## [0.9.0](https://github.com/polinom-io/px-workflows-public/compare/v0.8.0...v0.9.0) (2026-12-01)


### Features

* **publish-node:** add dry-run workflow, check-script and access inputs ([#32](https://github.com/polinom-io/px-workflows-public/issues/32)) ([511a74c](https://github.com/polinom-io/px-workflows-public/commit/511a74c63ba49d6184ec723d419998c0a1f342fa))

## [0.8.0](https://github.com/polinom-io/px-workflows-public/compare/v0.7.0...v0.8.0) (2026-12-01)


### Features

* **ci-node:** add root-directory input for pnpm workspaces ([#30](https://github.com/polinom-io/px-workflows-public/issues/30)) ([aa37326](https://github.com/polinom-io/px-workflows-public/commit/aa37326bef5d3df54e0659dde7883e8e76d634c5))

## [0.7.0](https://github.com/polinom-io/px-workflows-public/compare/v0.6.0...v0.7.0) (2026-11-25)


### Features

* add reusable ios ci with macos cost controls ([#21](https://github.com/polinom-io/px-workflows-public/issues/21)) ([61e6f7c](https://github.com/polinom-io/px-workflows-public/commit/61e6f7c9af593767a23c468b29a83c219ce78b7c))

## [0.6.0](https://github.com/polinom-io/px-workflows-public/compare/v0.5.1...v0.6.0) (2026-11-25)


### Features

* **ci-node:** skip drafts and unchanged paths to cut ci cost ([#19](https://github.com/polinom-io/px-workflows-public/issues/19)) ([0843f12](https://github.com/polinom-io/px-workflows-public/commit/0843f12a8de11a4b2db69eb948afc05b2be96191))

## [0.5.1](https://github.com/polinom-io/px-workflows-public/compare/v0.5.0...v0.5.1) (2026-11-24)


### Bug Fixes

* reject negations after the secrets header in gitignore check ([#17](https://github.com/polinom-io/px-workflows-public/issues/17)) ([3fccde6](https://github.com/polinom-io/px-workflows-public/commit/3fccde6bdac1e20ff03d7a7191d5ea9987d0a224))

## [0.5.0](https://github.com/polinom-io/px-workflows-public/compare/v0.4.0...v0.5.0) (2026-11-24)


### Features

* add reusable gitignore order check ([#15](https://github.com/polinom-io/px-workflows-public/issues/15)) ([5d6d487](https://github.com/polinom-io/px-workflows-public/commit/5d6d4879370e9d67e72a7da8bbc1c47093fff1e2))

## [0.4.0](https://github.com/polinom-io/px-workflows-public/compare/v0.3.0...v0.4.0) (2026-11-24)


### Features

* add reusable pr template check workflow ([#12](https://github.com/polinom-io/px-workflows-public/issues/12)) ([4734cb4](https://github.com/polinom-io/px-workflows-public/commit/4734cb4989d706e463193a802b9a78bcf0720ced))


### Bug Fixes

* **pr-standard:** align the check with the org pr structure ([#14](https://github.com/polinom-io/px-workflows-public/issues/14)) ([60ef121](https://github.com/polinom-io/px-workflows-public/commit/60ef121ad0f4795d572616956eebbe64236cfd58))

## [0.3.0](https://github.com/polinom-io/px-workflows-public/compare/v0.2.0...v0.3.0) (2026-11-24)


### ⚠ BREAKING CHANGES

* **ci-node:** callers of ci-node.yml must grant packages: read in addition to contents: read, otherwise the run fails at startup.

### Features

* **ci-node:** install [@polinom-io](https://github.com/polinom-io) packages from GitHub Packages ([#9](https://github.com/polinom-io/px-workflows-public/issues/9)) ([c2b8030](https://github.com/polinom-io/px-workflows-public/commit/c2b8030c527a5b73566104464096427e4cf13ee7))
* **release-please:** serialize runs per ref with concurrency ([#10](https://github.com/polinom-io/px-workflows-public/issues/10)) ([f456ca2](https://github.com/polinom-io/px-workflows-public/commit/f456ca270e715b646e3ea92e97d8f0a23a2588d0))

## [0.2.0](https://github.com/polinom-io/px-workflows-public/compare/v0.1.0...v0.2.0) (2026-11-24)


### Features

* add reusable security scan workflow ([#7](https://github.com/polinom-io/px-workflows-public/issues/7)) ([603fca7](https://github.com/polinom-io/px-workflows-public/commit/603fca7aeb03f8c31217fd1a57193457d88fa0fc))


### Bug Fixes

* keep breaking changes on 0.x as minor bumps ([#5](https://github.com/polinom-io/px-workflows-public/issues/5)) ([fbf8e71](https://github.com/polinom-io/px-workflows-public/commit/fbf8e712ef6556c083e424c660d61d776bc9287c))

## 0.1.0 (2026-11-23)


### Features

* add reusable node ci and release-please workflows ([#1](https://github.com/polinom-io/px-workflows-public/issues/1)) ([b87d738](https://github.com/polinom-io/px-workflows-public/commit/b87d73819d9735c0b62e8d2bbfeb0ac4b0f6a6d7))


### Bug Fixes

* move publish to a separate reusable workflow ([#3](https://github.com/polinom-io/px-workflows-public/issues/3)) ([8f184e3](https://github.com/polinom-io/px-workflows-public/commit/8f184e32120e49fa5fcd13ece2d43d957dc376cb))
