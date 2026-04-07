#!/bin/bash
VERSION="v1.$(date +%s)"
git tag $VERSION
echo "Created version: $VERSION"