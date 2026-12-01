#!/bin/sh

if [ "$1" == "-h" ] || [ "$1" == "--help" ]; then
    echo "USAGE: $0 [options] [<Debug|Release|...>]"
    echo
    echo Builds CTR Studio for Linux. Optionally pass a configuration as the first argument, uses Debug by default.
    echo Be warned that this script modifies CTR Studio.csproj.
    echo
    echo Options:
    echo "  --no-restore: Do not restore the project before building. (forwarded to dotnet build)"
    exit 0
fi

EXTRA_FLAGS=""

if [ "$1" == "--no-restore" ]; then
    echo Building without restore.
    EXTRA_FLAGS="$EXTRA_FLAGS --no-restore"
    shift
fi

WORKDIR="$(pwd)"
echo "Working Directory: $WORKDIR"

CONFIGURATION="$1"
if [ ! "$CONFIGURATION" ]; then
    CONFIGURATION=Debug
fi
echo "Configuration: $CONFIGURATION (change by running ./BuildLinux.sh <Debug|Release|...>)"

echo "Copying CtrLibrary into bin (else build fails)..."
mkdir -p "$WORKDIR/CTR Studio/bin/$CONFIGURATION/net6.0/linux-x64/"
cp -R "$WORKDIR/Plugins" "$WORKDIR/CTR Studio/bin/$CONFIGURATION/net6.0/linux-x64/"
echo "Applying xcopy workaraound to CTR Studio.csproj"
sed -i 's|<Exec Command="xcopy.*|<Exec Command="cp ../Plugins/CtrLibrary/bin/$(Configuration)/net6.0 ../CTR\\ Studio/bin/$(Configuration)/net6.0/Plugins -r" />|' "$WORKDIR/CTR Studio/CTR Studio.csproj"

echo "Building now..."
if ! dotnet build --runtime linux-x64 --configuration "$CONFIGURATION" --self-contained "$WORKDIR/CTR Studio" $EXTRA_FLAGS; then
    echo "Build failed! Please look at the errors provided and open an issue if you can't solve them."
    exit 1;
fi

cp -R "$WORKDIR/CTR Studio/bin/$CONFIGURATION/net6.0/Plugins" "$WORKDIR/CTR Studio/bin/$CONFIGURATION/net6.0/linux-x64/" && echo "Success! Run './CTR\\ Studio/bin/$CONFIGURATION/net6.0/linux-x64/CTR\\ Studio' to launch!" || echo "Something went wrong!"
