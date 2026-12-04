# WASL

Read [General_Software_Development_Standards.md](General_Software_Development_Standards.md)
before changing code. In particular, every new feature follows its
"Feature folder structure (WASL)" section:

- `data/` → `models/`, `repos/`, `repos_impl/`
- `presentation/` → `view_model/` (`cubit/` + `states/`), `views/`, `widgets/`
- Anything shared by more than one feature goes in `lib/core/`.

Business rules and the data model are in [docs/](docs/README.md).
