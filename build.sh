#!/bin/bash
set -xe
dotnet build -c Release
cp bin/Release/net10.0/MikuGameServer.dll ../S1/
