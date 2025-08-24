hello:
  echo "Hello, world!"

nuke:
  #!/usr/bin/env -S uv run --script

  from aiida.manage.configuration import get_config

  config = get_config()
  for profile_name in config.profile_names:
      config.delete_profile(profile_name, delete_storage=False)

name := "aiida-quickstart"
postgres_pwd := env("POSTGRES_PASSWORD", "")

setup:
  #!/usr/bin/env bash

  : ${POSTGRES_PASSWORD:=$(grep 'POSTGRES_PASSWORD=' ~/.config/containers/systemd/postgres.container | cut -d= -f3)}

  uv run verdi presto --use-postgres --non-interactive --profile-name {{name}} --postgres-password="$POSTGRES_PASSWORD"
  