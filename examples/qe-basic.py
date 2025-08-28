"""Closely based on example from https://aiida-quantumespresso.readthedocs.io"""
from __future__ import annotations

from typing import TYPE_CHECKING

from aiida.engine import submit
from aiida.orm import Dict, KpointsData, StructureData, load_code, load_group
from ase.build import bulk

if TYPE_CHECKING:
    from aiida.engine.processes.builder import ProcessBuilder


def get_structure() -> StructureData:
    return StructureData(ase=bulk("Si", cubic=False))


def get_builder(structure: StructureData) -> ProcessBuilder:
    code = load_code("qe@conda-slurm-dft")
    builder = code.get_builder()

    builder.structure = structure
    pseudo_family = load_group("SSSP/1.3/PBE/efficiency")
    builder.pseudos = pseudo_family.get_pseudos(structure=structure)

    cutoff_wfc, cutoff_rho = pseudo_family.get_recommended_cutoffs(
        structure=structure, unit="Ry"
    )

    builder.parameters = Dict(
        {
            "CONTROL": {"calculation": "scf"},
            "SYSTEM": {
                "ecutwfc": cutoff_wfc,
                "ecutrho": cutoff_rho,
            },
        }
    )

    kpoints = KpointsData()
    kpoints.set_kpoints_mesh([2, 2, 2])
    builder.kpoints = kpoints

    builder.metadata.options = {
        "resources": {"num_machines": 1},
        "max_wallclock_seconds": 3600,
        "withmpi": True,
    }
    return builder


def main() -> None:
    calc_job_node = submit(get_builder(get_structure()))
    print(f"Submitted: {calc_job_node}")


if __name__ == '__main__':
    main()
