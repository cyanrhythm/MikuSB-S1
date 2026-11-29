#!/bin/bash
set -xe
dotnet run --project S1Admin/LuaGen -- S1Admin/LuaPatches S1Admin/LuaPatches.g.cs
dotnet build -c Release
cp bin/Release/net10.0/MikuGameServer.dll ../S1/
