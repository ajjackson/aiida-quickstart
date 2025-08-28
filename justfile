name := "aiida-quickstart"

# List all recipes
default:
  @just --list

# Delete aiida profiles (and most other things)
nuke:
  #!/usr/bin/env -S uv run --script

  from aiida.manage.configuration import get_config

  config = get_config()
  for profile_name in config.profile_names:
      config.delete_profile(profile_name, delete_storage=False)

# Setup user profile and local conda/slurm computer
setup: setup-profile setup-conda-computer

# Setup default profile
setup-profile:
  #!/usr/bin/env fish

  if test -z "$POSTGRES_PASSWORD"
      set POSTGRES_PASSWORD (grep 'POSTGRES_PASSWORD=' ~/.config/containers/systemd/postgres.container | cut -d= -f3)
  end

  uv run verdi presto --use-postgres --non-interactive --profile-name {{name}} --postgres-password="$POSTGRES_PASSWORD"

# Setup a "computer" that uses local Slurm queue and micromamba "dft" env
setup-conda-computer:
  #!/usr/bin/env fish
  set N_CPU (lscpu | grep '^CPU(s): ' | rev | cut --delimiter=' ' -f 1 | rev)
  uv run verdi computer setup --config config/computer-slurm-conda-dft.yml --mpiprocs-per-machine={$N_CPU} --non-interactive
  uv run verdi -p aiida-quickstart computer configure core.local conda-slurm-dft --safe-interval 0.25 --non-interactive

# Install Quantum Espresso, pseudopotentials and related aiida config
setup-qe:
  #!/usr/bin/env fish
  if test -z (micromamba env list -q | awk '/^\s+dft/ { print $1 }')
    micromamba create -n dft
  end

  micromamba install -y -n dft qe

  uv run verdi code create core.code.installed --config config/code-qe-conda.yml --non-interactive
  uv run aiida-pseudo install sssp -p efficiency
  uv run aiida-pseudo install sssp -p precision
