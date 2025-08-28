hello:
  echo "Hello, world!"

nuke:
  #!/usr/bin/env -S uv run --script

  from aiida.manage.configuration import get_config

  config = get_config()
  for profile_name in config.profile_names:
      config.delete_profile(profile_name, delete_storage=False)

name := "aiida-quickstart"

setup: setup-profile setup-conda-computer

setup-profile:
  #!/usr/bin/env fish

  if test -z "$POSTGRES_PASSWORD"
      set POSTGRES_PASSWORD (grep 'POSTGRES_PASSWORD=' ~/.config/containers/systemd/postgres.container | cut -d= -f3)
  end

  uv run verdi presto --use-postgres --non-interactive --profile-name {{name}} --postgres-password="$POSTGRES_PASSWORD"

setup-conda-computer:
  #!/usr/bin/env fish
  set N_CPU (lscpu | grep '^CPU(s): ' | rev | cut --delimiter=' ' -f 1 | rev)
  uv run verdi computer setup --config config/computer-slurm-conda-dft.yml --mpiprocs-per-machine={$N_CPU} --non-interactive
  uv run verdi -p aiida-quickstart computer configure core.local conda-slurm-dft --safe-interval 0.25 --non-interactive

setup-qe:
  #!/usr/bin/env fish
  if test -z (micromamba env list -q | awk '/^\s+dft/ { print $1 }')
    micromamba create -n dft
  end

  micromamba install -y -n dft qe
