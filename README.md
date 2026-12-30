# asdf-automatio

[asdf](https://asdf-vm.com) and [mise](https://mise.jdx.dev) plugin for the [automatio](https://github.com/automatio-co/cli) command: give a task to an Automatio AI agent from the terminal, search the web, read a page, take a screenshot.

```sh
asdf plugin add automatio https://github.com/automatio-co/asdf-automatio.git
asdf install automatio latest
asdf set --home automatio latest

automatio login
automatio run "Compare the three newest Node.js releases and list what breaks"
```

With mise:

```sh
mise plugin install automatio https://github.com/automatio-co/asdf-automatio.git
mise use automatio@latest
```

You need bash, curl, git and tar, and an API key from [automatio.ai/integrations](https://automatio.ai/integrations?tab=api-keys). An account is free to start.

The plugin loads the build for your system from the [releases](https://github.com/automatio-co/cli/releases) (Linux and macOS, 64-bit Intel and ARM) and checks its checksum before it unpacks it.

Help: [open an issue](https://github.com/automatio-co/asdf-automatio/issues) or write to support@automatio.ai. MIT license.
