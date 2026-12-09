# Customize the MATLAB Sandbox Image

This guide shows you how to build and customize the Docker&reg; container image using the MATLAB&reg; Package Manager (`mpm`). MATLAB Sandbox uses this container image to run MATLAB. Build a custom image when your project needs MATLAB products or system packages that the default MATLAB Sandbox image does not include.

## Requirements

* Docker. Build the image in the same [Docker context](https://docs.docker.com/engine/manage-resources/contexts/) that MATLAB Sandbox uses, or push it to a registry that MATLAB Sandbox can pull from.

## Build Instructions

### Get Sources

Access the Dockerfile either by copying this folder into your own project, or by cloning this repository and then navigating to the `container-image` folder.

```sh
git clone https://github.com/matlab/matlab-sandbox.git
cd matlab-sandbox/container-image
```

### Build the Image

Build the image with a name and tag of your choice.

```sh
docker build --pull --platform linux/amd64 -t matlab-sandbox-custom:local .
```

MATLAB Sandbox runs the MATLAB container as `linux/amd64`, so you must build the image with `--platform linux/amd64`, even on macOS with Apple silicon.

## Customize the Image

By default, the Dockerfile installs the latest available MATLAB release without any additional toolboxes or products in the `/opt/matlab/${MATLAB_RELEASE}` folder.

Use the options below to customize your build.

### Customize MATLAB Release, MATLAB Product List, and Base Image

The Dockerfile supports these Docker build-time variables:

| Argument Name | Default value | Description |
|---------------|---------------|-------------|
| `MATLAB_RELEASE` | `R2026b` | MATLAB release to install, for example, `R2026a`. |
| `MATLAB_PRODUCT_LIST` | `MATLAB` | Space-separated list of products to install, for example, `MATLAB Simulink Deep_Learning_Toolbox`. |
| `BASE_IMAGE` | `mathworks/matlab-deps` | Base image to build on top of. The image must have a tag that matches `MATLAB_RELEASE`. |

Use these arguments with the `docker build` command to customize your image.

### Build an Image for a Different MATLAB Release

For example, to build an image for MATLAB R2026a, use this command.

```sh
docker build --pull --platform linux/amd64 --build-arg MATLAB_RELEASE=R2026a -t matlab-sandbox-custom:R2026a .
```

### Build an Image with a Specific Set of Products

For example, to build an image with MATLAB and Simulink&reg;, use this command.

```sh
docker build --pull --platform linux/amd64 --build-arg MATLAB_PRODUCT_LIST='MATLAB Simulink' -t matlab-sandbox-custom:local .
```

`MATLAB_PRODUCT_LIST` is passed to the `--products` option of [`mpm install`](https://www.mathworks.com/help/install/ug/mpminstall.html). Replace spaces with underscores in product names, for example, `Deep_Learning_Toolbox`. For the full list of products and support packages that `mpm` can install, see the input file for your release in the [`mpm-input-files`](https://github.com/mathworks-ref-arch/matlab-dockerfile/tree/main/mpm-input-files) folder.

### Build an Image with Additional System Packages

To install extra operating system packages, add the package names to the `apt-get install` list in the Dockerfile. For example, to include Git&trade; in your custom image, add `git` to the end of the list.

```dockerfile
    && apt-get install --no-install-recommends --yes \
    python3-pip \
    xvfb \
    git \
```

Then build the image.

```sh
docker build --pull --platform linux/amd64 -t matlab-sandbox-custom:local .
```

## Use the Image with MATLAB Sandbox

To start a sandbox with your customized image, pass the image name and tag to the `start` command.

```sh
matlab-sandbox start --matlab-image matlab-sandbox-custom:local
```

To use the image for a project every time, set it in the project configuration file, `.matlab-sandbox.yaml`.

```yaml
start:
  matlab-image: matlab-sandbox-custom:local
```

You can also set the `MW_MATLAB_SANDBOX_START_MATLAB_IMAGE` environment variable to the image name and tag.

If MATLAB Sandbox runs on another machine, such as a continuous integration (CI) runner, push the image to a registry that Docker on that machine can access. Then use the full registry reference instead of the local name and tag.

---

Copyright 2026 The MathWorks, Inc.

---
