#!/bin/bash
# Copyright 2026 The MathWorks, Inc.

# Replace this shell with matlab-proxy-app so it receives signals directly
# (SIGTERM from 'docker stop', SIGINT from Ctrl+C).
exec matlab-proxy-app
