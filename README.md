# Pytest Explorer

Pytest Explorer is a standalone NiceGUI application for discovering, selecting,
and running tests in configured external pytest projects. The external test
project and its virtual environment are not modified by the application.

## Features

- Discover tests with the configured project interpreter and `pytest --collect-only`.
- Browse directories, files, classes, and individual tests; filter and select groups.
- Run selected tests asynchronously with live output, counts, elapsed time, and stop.
- Keep each run's full `pytest.log`, self-contained HTML report, and history entry.

## Docker image

GitHub Actions tests and builds the image on pushes to `main` and version tags
(`v*`). The multi-architecture image is published to
[`ghcr.io/danygutmann/pytest-explorer`](https://github.com/danygutmann/Pytest-Explorer/pkgs/container/pytest-explorer)
for `linux/amd64` and `linux/arm64`. Pull it without cloning or building the
repository:

```bash
docker pull ghcr.io/danygutmann/pytest-explorer:latest
```

After the first successful publication, set the container package visibility to
**Public** in GitHub Packages to allow anonymous pulls. If it remains private,
authenticate with `docker login ghcr.io` first.

The image contains the application and its default `config/projects.json`; it
does not contain the configured test projects or their Python environments.
The paths in that config must also exist inside the container. On the Raspberry
Pi described below, create a persistent data directory and start the container
with the project and interpreter paths mounted:

```bash
sudo mkdir -p /opt/pytest-explorer/data
sudo chown "$(id -u):$(id -g)" /opt/pytest-explorer/data

docker run -d \
  --name pytest-explorer \
  --restart unless-stopped \
  --user "$(id -u):$(id -g)" \
  -p 8080:8080 \
  -e PYTEST_EXPLORER_DATA_DIR=/data \
  --mount type=bind,src=/opt/pytest-projects,dst=/opt/pytest-projects \
  --mount type=bind,src=/home/pi/ctc_ta_vtc_ngcp_coretura_smoke_test,dst=/home/pi/ctc_ta_vtc_ngcp_coretura_smoke_test \
  --mount type=bind,src=/opt/pytest-explorer/data,dst=/data \
  ghcr.io/danygutmann/pytest-explorer:latest
```

The configured interpreter and its dependencies must be usable inside the
Debian-based Python 3.12 container; a host virtual environment is not
necessarily compatible. Tests that need host hardware also require explicit
Docker device mappings. For a different project configuration, mount a JSON
file and set `PYTEST_EXPLORER_CONFIG` to its path in the container. The app has
no user authentication; use a trusted network and restrict port 8080 with the
host firewall.

## Raspberry Pi installation (without Docker)

Use Python 3.10 or later and install Pytest Explorer in its own virtual environment:

```bash
git clone https://github.com/danygutmann/Pytest-Explorer.git
cd Pytest-Explorer
python3 -m venv .venv
. .venv/bin/activate
pip install -r requirements.txt
```

Create the preferred project symlink (or configure the actual directory directly):

```bash
sudo mkdir -p /opt/pytest-projects
sudo ln -s /home/pi/ctc_ta_vtc_ngcp_coretura_smoke_test /opt/pytest-projects/ngcp
```

Edit [`config/projects.json`](config/projects.json) to set each project's stable
`id`, display `name`, project `path`, and the project's existing `python`
interpreter. Add another object to `projects` to configure another project.
The app only runs configured projects; paths and test selectors are never passed
through a shell. The configuration and interpreter must exist when the app starts.

Start the application:

```bash
python -m pytest_explorer
```

Open `http://<raspberry-pi-address>:8080`. Set `PYTEST_EXPLORER_HOST`,
`PYTEST_EXPLORER_PORT`, `PYTEST_EXPLORER_CONFIG`, or
`PYTEST_EXPLORER_DATA_DIR` to override the defaults. The default listener accepts
LAN connections; use a trusted network and restrict port 8080 with the host
firewall. The application does not provide user authentication.

## Development and tests

Run the focused standard-library tests with:

```bash
python -m unittest discover -s tests -v
```

Pytest is provided by each configured test project's interpreter, not by this
application. Do not start real hardware tests without explicit authorization.
