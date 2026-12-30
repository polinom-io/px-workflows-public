---
px-visibility: public
px-managed: true
---
# Tech stacks

## 1. Scope

1.1 Before working in a repo, read the stack files present in its `.ai/engineering/tech-stacks/`: the sync copies only the ones matching the repo's `stack-*` topics (see Declaring stacks). Rules in `development-workflow.md` apply to every stack; these files add only what is specific to one.

## 2. Platforms

| Platform | Read | Where it is used |
| --- | --- | --- |
| Web (apps and sites) | `web.md`, `node-typescript.md` | Platform web; px-ds web package and tokens; the public website |
| Mobile | `flutter.md`; `swift-ios.md` for native iOS; `kotlin-android.md` for native Android | Platform app; px-ds Flutter package; iOS reference architecture repo |
| Backend | `node-typescript.md` | Platform backend; serverless API showcase repo |
| Shared tooling | `node-typescript.md` | Lint and format config packages |
| Python scripts and CI tools | `python.md` | Any repo with Python code or a Python tool in CI |
| Infrastructure | the repo's own AGENTS.md | Infrastructure and context repos |

## 3. Layers

3.1 A stack is a set of layers. **Complementary** layers are used together; a **one-of** layer has a single org choice, and an app never mixes it with an alternative; a **default** layer has an org choice that another option may replace only through a PR to these files that says why.

| Platform | Layer | Org choice | Kind | Not used |
| --- | --- | --- | --- | --- |
| Web, backend, tooling | Language | TypeScript | One-of | JavaScript in new code (legacy only) |
| Web, backend, tooling | Runtime and packages | Node.js (pinned LTS) + pnpm | One-of | npm, yarn |
| Web | Framework | Astro, for apps and sites | Default | Another framework without a PR |
| Web | UI components | React (Astro islands, px-ds React package) | One-of | Vue, Svelte, Angular |
| Web | Styling | CSS with px-ds tokens | Complementary | CSS frameworks or UI kits that duplicate px-ds |
| Web | Analytics | Google Analytics 4 | Complementary | Other trackers without review |
| Mobile | Cross-platform app | Flutter / Dart | One-of | Other cross-platform frameworks |
| Mobile | State management | BLoC (`flutter_bloc`) | One-of | Riverpod, Provider, GetX, MobX |
| Mobile | Local database (L3–L5) | Drift + SQLCipher | Default | Unencrypted SQLite for user data |
| Mobile | Analytics | Firebase Analytics | Complementary | Other trackers without review |
| Mobile | Crash reporting | Firebase Crashlytics | Complementary | Other crash reporters without review |
| Mobile | Native iOS | Swift + Swift Package Manager | Reference architecture only | CocoaPods, Carthage |
| Mobile | Native iOS UI | SwiftUI | One-of | UIKit in new screens (only to wrap what SwiftUI lacks) |
| Mobile | Native Android | Kotlin + Gradle (Kotlin DSL) | Only where Flutter can't do the job | Java in new code, Groovy build scripts |
| Mobile | Native Android UI | Jetpack Compose | One-of | XML Views in new screens (only to wrap what Compose lacks) |
| Backend | Compute | Serverless on AWS (Node.js + TypeScript) | One-of | — |
| All | Telemetry | OpenTelemetry (traces, metrics, logs; OTLP export) | Complementary | Vendor SDKs as the primary instrumentation |

3.2 A typical web app or site is Astro + React islands + TypeScript + px-ds tokens + Google Analytics 4 + OpenTelemetry. A mobile app is Flutter + BLoC + Drift/SQLCipher + px-ds tokens + Firebase Analytics and Crashlytics. Changing a one-of choice, or adding a layer, needs a PR to these files first.

## 4. Repo roles

4.1 Moved to `architecture.md` section 3.

## 5. Analytics and personal data

5.1 Analytics load only after consent, never send personal data (names, emails, RUT, IDs that identify a person) or health data, and use pseudonymous IDs. Follow `data-protection.md` where the repo has it; Ley 21.719 applies.

5.2 Health products send no analytics events that reveal a condition, treatment or symptom, not even in event names or parameters.

## 6. Telemetry (OpenTelemetry)

6.1 Moved to `architecture.md` section 8.

## 7. Declaring stacks

7.1 Every repo declares its stacks as GitHub topics, one per stack file it uses: `stack-node-typescript`, `stack-web`, `stack-flutter`, `stack-swift-ios`, `stack-kotlin-android`, `stack-python`. A monorepo lists every stack it contains. The context sync reads these topics and copies only the matching files, so a repo never loads rules for stacks it doesn't use.

7.2 Set the topics when the repo is created, and update them in the same PR that adds or removes a stack (topics are repo settings, changed by a maintainer).

7.3 A repo with no `stack-*` topics gets only this index. Repos without application code (infrastructure, context) need none.

7.4 Shared stack files hold rules common to several stacks and have no topic of their own: the sync adds them when the repo declares one of those stacks. `ios-signing.md` comes with `stack-flutter` or `stack-swift-ios`; `jvm.md` comes with `stack-flutter` or `stack-kotlin-android`.

7.5 Some stacks also bring skills: the sync copies them to `.agents/skills/` and `.claude/skills/` and lists them in `.ai/synced-skills.txt`. Never edit a listed skill in the repo, because the next sync replaces it, and never give the repo's own skill a listed name.

## 8. Adding a stack

8.1 A new language, framework or layer needs its entry here, a file and a `stack-<name>` topic (version pinning, package manager, CI setup, checks, supply chain), agreed in a PR, before the first repo uses it.
