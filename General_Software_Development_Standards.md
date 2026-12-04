# General Software Development Standards

A reusable set of engineering principles for building maintainable,
reliable, secure, and efficient software applications.

These standards are technology-agnostic by default. Apply the relevant
guidance to the project's existing stack, architecture, and conventions.
Do not force a technology, pattern, or tool when it does not fit the
project.

## 1. Understand Before Changing

-   Inspect the existing project structure, conventions, and related
    implementation before editing.
-   Understand the task, expected behavior, dependencies, and possible
    side effects.
-   Prefer targeted changes over broad rewrites.
-   Preserve existing behavior unless the task explicitly requires
    changing it.
-   Do not assume missing requirements; ask a focused question when an
    ambiguity materially affects the implementation.

## 2. Architecture & Separation of Concerns

-   Keep responsibilities clearly separated.
-   Organize code into cohesive modules with clear boundaries.
-   Keep presentation/UI, business logic, and data access separate where
    appropriate for the project.
-   Avoid unnecessary layers, abstractions, design patterns, or
    frameworks.
-   Follow the architecture already established by the project unless
    there is a strong, explained reason to improve it.
-   Make dependencies explicit and keep coupling low.

### Feature folder structure (WASL)

Every feature under `lib/features/<feature>/` uses exactly two layers:

```text
lib/features/<feature>/
├── data/
│   ├── models/        # plain data classes, toMap/fromMap
│   ├── repos/         # abstract repository contracts
│   └── repos_impl/    # Firebase/HTTP implementations of the contracts
└── presentation/
    ├── view_model/
    │   ├── cubit/     # Cubits only
    │   └── states/    # states and form-data holders
    ├── views/         # screens (one entry view per route/tab)
    └── widgets/       # widgets used only by this feature
```

-   Widgets, styles and helpers used by more than one feature go to
    `lib/core/` (for example form fields in `core/widgets/inputs`), not
    into a feature.
-   Feature strings live in `lib/core/lang/` as an `AppStrings`
    extension.
-   `presentation` may import `data`; `data` never imports
    `presentation`.

## 3. State & Data Flow

-   Use the state-management approach already adopted by the project.
-   Keep business logic out of UI components.
-   Keep state ownership clear and predictable.
-   Avoid unnecessary mutable state and duplicated sources of truth.
-   Do not use local UI state mechanisms for complex or shared
    application state when a dedicated state-management solution is
    appropriate.
-   Handle loading, empty, success, and error states intentionally.

## 4. Dependency Management

-   Reuse the project's existing dependency-injection and
    service-registration approach.
-   Avoid creating service, repository, or client instances arbitrarily
    throughout the UI.
-   Do not add packages or external services without a clear need.
-   Consider package maintenance, compatibility, security, size, and
    long-term cost before adding a dependency.
-   Keep configuration and secrets out of source code.

## 5. Code Quality & Maintainability

-   Prefer readable, straightforward code over clever or unnecessarily
    compact implementations.
-   Use clear, consistent names for variables, functions, classes, and
    files.
-   Keep functions, classes, and modules focused on well-defined
    responsibilities.
-   Avoid duplicated logic; extract shared code when doing so genuinely
    improves clarity.
-   Avoid oversized files and components with unrelated
    responsibilities.
-   Follow the language and framework conventions used by the project.
-   Add comments to explain intent or non-obvious decisions, not to
    narrate obvious code.
-   Remove dead code and unused imports introduced by the change.
-   Do not perform unrelated refactoring as part of a focused task.

## 6. UI/UX & Accessibility

-   Keep interfaces consistent, clear, responsive, and appropriate for
    the product.
-   Prioritize usability and understandable user flows over visual
    effects.
-   Reuse established design tokens and shared components.
-   Handle different screen sizes and supported input methods.
-   Provide meaningful loading, empty, error, and success feedback.
-   Consider accessibility, readable contrast, text scaling, keyboard
    navigation, and semantic labels where relevant.
-   Support localization and right-to-left layouts when required by the
    product.
-   Avoid hardcoded user-facing strings when the project supports
    localization.

## 7. Performance & Resource Efficiency

-   Avoid unnecessary network requests, database reads/writes,
    listeners, rebuilds, and background work.
-   Reuse or cache data when appropriate, while considering freshness
    and invalidation.
-   Paginate or progressively load large datasets.
-   Avoid loading large amounts of data only to filter or transform a
    small subset locally.
-   Dispose of or cancel resources when they are no longer needed.
-   Consider memory, CPU, startup time, bandwidth, battery, and
    infrastructure costs.
-   Measure or profile suspected bottlenecks before introducing complex
    optimizations.
-   Consider expected usage and growth, not only a single-user
    development environment.

## 8. Data Integrity & Business Rules

-   Treat validation and data integrity as application-wide
    responsibilities, not UI-only concerns.
-   Validate inputs at appropriate boundaries.
-   Keep business rules in a clear, reusable location.
-   Protect important operations against accidental duplication and
    partial failure.
-   Use transactions, atomic operations, idempotency, or equivalent
    mechanisms when the data store and use case require them.
-   Handle concurrency and conflicting updates intentionally.
-   Preserve historical data needed for audits, reporting, or correct
    calculations.
-   Plan schema and data changes with backward compatibility and
    migration needs in mind.
-   Do not hide missing or invalid data behind arbitrary default values.

## 9. Security & Privacy

-   Apply least-privilege access.
-   Enforce authorization at trusted server or data-access boundaries;
    do not rely on UI visibility as security.
-   Validate and sanitize untrusted input.
-   Protect credentials, tokens, personal data, and other secrets.
-   Never commit secrets or private keys to source control.
-   Use secure transport and appropriate storage for sensitive
    information.
-   Avoid logging passwords, tokens, payment details, or unnecessary
    personal data.
-   Review permissions, access rules, file uploads, and external
    integrations.
-   Consider abuse cases, rate limits, and safe error messages where
    relevant.

## 10. Error Handling & Reliability

-   Handle expected failures explicitly and consistently.
-   Do not silently swallow errors.
-   Show users useful messages without exposing internal details or
    sensitive data.
-   Keep diagnostic information available through appropriate logging
    and monitoring.
-   Consider timeouts, retries, offline behavior, and partial failures
    where relevant.
-   Make retry behavior safe; avoid repeating non-idempotent operations.
-   Ensure cleanup and resource disposal happen reliably.

## 11. Testing & Verification

-   Add or update tests for meaningful behavior changes.
-   Test business rules, edge cases, validation, and failure scenarios.
-   Use unit, integration, and end-to-end tests where appropriate to the
    project.
-   Avoid tests that merely duplicate implementation details.
-   Run the relevant test suite and static analysis, linting,
    formatting, or type checks available in the project.
-   Review test results; do not claim checks passed unless they were
    actually run.
-   If a check cannot be run, state that clearly and explain what
    remains unverified.

## 12. Database, APIs & External Services

-   Follow existing API and data-access conventions.
-   Avoid breaking changes to public interfaces without an explicit
    migration plan.
-   Validate data received from external services.
-   Handle pagination, rate limits, timeouts, and service
    unavailability.
-   Minimize unnecessary API calls and payload sizes.
-   Version or migrate schemas and contracts carefully.
-   Document important integration assumptions and operational
    requirements.

## 13. Git & Change Management

-   Keep changes focused and reviewable.
-   Do not overwrite unrelated user changes.
-   Do not run destructive commands or remove data without explicit
    authorization.
-   Avoid committing generated files, local configuration, secrets, or
    temporary artifacts unless the project requires them.
-   Summarize important changes and any migration or deployment steps.
-   Call out risks and follow-up work honestly.

## 14. Documentation

-   Update documentation when behavior, configuration, setup,
    architecture, or operational procedures change.
-   Document non-obvious decisions and important constraints.
-   Keep instructions accurate and concise.
-   Do not create documentation that simply repeats the code without
    adding useful context.

## 15. Recommended Workflow for Every Task

### Before implementation

1.  Read the relevant code and project instructions.
2.  Identify the expected behavior and acceptance criteria.
3.  Trace affected components, data flows, and integrations.
4.  Check for existing utilities or patterns that should be reused.
5.  Identify security, compatibility, performance, and data-migration
    risks.

### During implementation

1.  Make the smallest complete change that solves the task.
2.  Follow existing conventions and architecture.
3.  Keep responsibilities separated.
4.  Preserve unrelated functionality and user changes.
5.  Avoid unnecessary dependencies and abstractions.
6.  Add validation and tests where appropriate.

### After implementation

1.  Review the complete diff for unintended changes.
2.  Run relevant tests, static analysis, linting, and formatting checks.
3.  Verify important success, failure, empty, and edge cases.
4.  Review performance, security, and data-integrity implications.
5.  Update documentation if needed.
6.  Report what changed, what was tested, and what remains unverified.

## 16. Core Principle

**Choose the simplest design that correctly solves the problem and fits
the project. Optimize for clarity, correctness, security,
maintainability, and sustainable operation---not for unnecessary
complexity or code volume.**

These standards are guidelines, not a mandate to force the same
architecture or tools on every application. Project-specific
requirements and established conventions take precedence when they are
sound and explicitly understood.
