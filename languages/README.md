# Language workshop

These are independent language implementations maintained in Lashon Studio.
Their complete source histories were imported without squashing. Their
interpreters are not replaced by Lashon PEG, and they are not automatically
included in the ParserCraft wheel.

| Project | Directory | License |
| --- | --- | --- |
| Gulf of Mexico | [gulf-of-mexico](gulf-of-mexico/README.md) | MIT |
| Lake Ontario BASIC | [lake-ontario](lake-ontario/README.md) | MIT |

Use Python 3.11 to 3.14 in a virtual environment for both projects.
From the repository root, after installing Lashon:

```sh
python -m pip install -e "languages/gulf-of-mexico[ide]"
python -m pip install -e languages/lake-ontario
lashon-ide
```

Select **Languages** to launch either installed IDE in a separate process.
Use File > Open Project for the built-in reference projects. Tk must be available for Lake Ontario.
The Gulf of Mexico IDE needs optional PySide6. The same standalone CLI entry
points remain available: `gom`, `lake-ontario-cli`, and
`lake-ontario-basic`. No dependencies are downloaded by the menu.

For independent testing, install each project in its own environment and run
`python -m pytest -q` from its directory. The root CI runs these suites
separately. Nested historical GitHub workflows are retained for reference
but are not active GitHub Actions in the consolidated repository. Packaging and
publishing remain separate; no new releases are implied by this import.
