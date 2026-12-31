We should create a new 'marshal' branch in this repo with the new structure.

The tree shall look like the following from the root of the repo

The playbook provided files and dirs (the vanilla playbook):

- AGENTS.md -- a small stub for vanilla playbook, with a few lines to lay the land when this is a parent repo.
- .agents -- the directory containing all playbook rules, skills and agents. To separate the playbook skills with the project ones, all playbook skills, rules and agents can be prefixed with 'dev-' like many of them already do. We should rename the rest.
- playbook/ -- this directory contains all of the rest files in playbook. I has 'docs/', 'scripts/', 'configs/', '.dev-notes/', AGENTS.md.

These are additional for the parent playbook:
- .dev-notes/ -- exclusively for the children (or sub-modules's work).
- modules/ -- contains all the sub-modules
- EXCLUSIVE.md -- a small file with one line. The presence of this file tells that this is the exclusive parent to a single child. That is, a single sub-module.
- docs/
- scripts/

All playbook related dev-notes files go into 'playbook/.dev-notes'. It stays separate from the children's work.

We may need some minor tweaks to let skills like workon get the right directory when the repo is the vanilla playbook or a parent playbook. I want the agents to be clear which .dev-notes to access for vanilla and parent repos.

