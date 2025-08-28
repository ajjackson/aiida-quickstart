# Quick setup for AiiDA on a clean machine

This is ajjackson's opinionated setup, intended for STFC cloud machines.

### Some technical decisions that I think are generally good:

- This assumes containerised Postgres and RabbitMQ are setup and
  running in userspace via Podman Quadlets. The database is stored in
  a podman volume.

- Independent aiida/plugin combinations should be installed and
  managed as uv environments.

- The AiiDA installation and profile(s) will have a fairly short life
  (of order weeks), then the VM is destroyed. Results will be exported
  and archived elsewhere. This means it is safe to use up-to-date
  versions of packages without impacting other projects; all that
  matters for consistency is that the archives can be combined into
  some other AiiDA instance when needed.

### Opinionated things that make things life easy but might not survive long-term

- Use [just](https://github.com/casey/just) to manage deployment
  scripts. This makes prototyping more manageable than a single
  mega-script, and makes it simple to define multiple tasks such as
  cleanup and optional codes.

- Use the [fish](https://fishshell.com/) shell for scripting. I find
  fish scripts to be more readable than bash, even if sometimes more
  verbose.

### Questionable aspects:

- The postgres password is read from the quadlets config, which holds
  it in plaintext. This seems ok for personal use. You _really_
  shouldn't let third-parties submit unsanitised data or commands to
  this machine.