# Evals

One folder per skill. Each YAML file is one task.

```yaml
skill: <skill name>
prompt: what the user asks the agent
fixture: folder with the starting project, relative to the eval file
checks:
  - run: shell command run in the project after the agent finishes
    expect: pass | fail | empty
```

`expect: empty` means the command must pass and print nothing.

TODO: runner.
