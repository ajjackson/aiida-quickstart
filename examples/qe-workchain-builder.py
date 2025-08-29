from __future__ import annotations

from typing import TYPE_CHECKING

from aiida.engine import submit
from aiida.orm import Dict, KpointsData, StructureData, load_code, load_group
from aiida.plugins import WorkflowFactory
from ase.build import bulk

if TYPE_CHECKING:
    from aiida.engine.processes.builder import ProcessBuilder


def get_structure() -> StructureData:
    return StructureData(ase=bulk("Si", cubic=False))


def get_builder(structure: StructureData) -> ProcessBuilder:
    workchain = WorkflowFactory("quantumespresso.pw.base")
    builder = workchain.get_builder_from_protocol(
        code=load_code("qe@conda-slurm-dft"),
        structure=structure,
        overrides={
            "pseudo_family": "SSSP/1.3/PBE/precision",
            "kpoints_distance": 0.2,
        }
    )
    builder["pw"]["parameters"]["SYSTEM"]["input_dft"] = "B86bPBE"
    builder["pw"]["parameters"]["SYSTEM"]["vdw_corr"] = "XDM"

    return builder


def main() -> None:
    builder = get_builder(get_structure())

    calc_job_node = submit(get_builder(get_structure()))
    print(f"Submitted: {calc_job_node}")


if __name__ == '__main__':
    main()
