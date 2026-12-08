# Praxis Corporis

Praxis Corporis is a desktop 3D anatomy explorer for medical students. Start with the whole body, bring the heart into focus, and move its chambers apart to see how they sit together. Restore the anatomy in place or save the view with your own study notes.

![Windows study workspace with the heart selected, chamber labels on the model, and the anatomy tree and source inspector on either side](docs/prototype/windows-part-actions-native-chest-female.png)

*The guided chest view in the female Human Reference Atlas model. Selecting the heart reveals its source record and the parts available for inspection.*

## Inside the viewer

- **Explore a reference body.** Search for a structure by name or source ID, orbit it, and hide or fade nearby anatomy. Choose between male and female Human Reference Atlas models, a separate BodyParts3D male model, and focused bone and spinal studies.
- **Follow the heart to the lungs.** The guided chest study lets you separate the chambers, follow either lung branch, and return to your starting view. Study cards link to related structures and sources. Entries without a 3D model are marked in search.
- **Build a study collection.** Save a camera angle and anatomy arrangement with a personal note. Search your saved views or export them to reopen on another machine.

### A closer look

| Inspect a bone | Revisit a saved view |
| --- | --- |
| ![Male BodyParts3D bone study in the Windows viewer](docs/prototype/windows-part-actions-native-bones-bodyparts-male-bones-study.png) | ![Saved-view library with personal study notes](docs/prototype/windows-study-notes-female.png) |

## Run it locally

Packaged trial builds include the runtime and anatomy assets. If you have a Windows or macOS trial archive, follow the [desktop build guide](docs/NATIVE_BUILDS.md).

For a source checkout, install **Godot 4.7.2 Standard** and **Python 3.10 or newer**. Run these commands from the repository root.

```sh
python3 tools/fetch_assets.py
godot --headless --path . --script tools/prepare_assets.gd
godot --path .
```

On Windows, use `python` if that is your Python command. The [prototype guide](docs/PROTOTYPE.md) covers asset preparation, controls, and platform-specific setup.

## Project status and sources

Praxis Corporis is an educational prototype in private desktop trials. Coverage varies by reference, and the anatomy and draft condition summaries await medical review. The condition summaries identify the relevant anatomy. Windows trial builds have been tested. Acceptance testing on Mac hardware remains open. See the [production readiness report](docs/PRODUCTION_READINESS.md).

The models draw on the Human Reference Atlas, the Visible Human Project, and BodyParts3D. Each source retains its own terms. The application code is proprietary, all rights reserved; see [LICENSE](LICENSE). See [asset credits and licences](ATTRIBUTIONS.md).

[Study workspace guide](docs/STUDY_WORKSPACE.md) · [Anatomy and study content](docs/BODY_STUDY_CONTENT.md) · [Roadmap](docs/ROADMAP.md) · [Contributing](CONTRIBUTING.md)
