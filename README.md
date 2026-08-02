# elfcmp_dotnet

There are old Linux machines floating around everywhere that no one want to touch. But suddenly one day, you have to add something to it to run. You develop it in brand new .Net 10 and when you try to deploy, you find the old Linux distribution is not supported.

glibc changes over time, and when a function is changed, it adds a symbol version to it, so that programs compiled with old glibc running on new glic will use an old version of the function, and programs compiled with new glibc will use a new version of the function. When you copy your program compiled with new glibc and move it to a Linux machine with old glibc, it doesn't run.

I was thinking about the glibc compatibility issue for a long time. For our own programs, we can link with static [musl](https://en.wikipedia.org/wiki/Musl). But if you use dynamic link to call to X11 or you expose your code as a dynamic library, you just can not statically link to musl. For other people's program that you don't want to build, or you don't have source, it's also a big problem. And this is my recent try with it: [elfcmp](https://github.com/IanusInferus/elfcmp), it patches your program and replaces the missing symbols with specified ones, then the program can run on machine with lower glibc versions.

This is the process to patch [.Net 10.0](https://dotnet.microsoft.com/en-us/download/dotnet/10.0) Linux runtime to run on Ubuntu 14.04. The minimum official supported version is Ubuntu 18.04 glibc 2.27. But Ubuntu 14.04 has glibc 2.19 and kernel 3.13.0-147-generic. We do some patching and it runs.

## Download

ASP.Net Core 10.0 Linux Runtime (tarball, which supports minimum glibc)

    cd ~
    wget https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/10.0.10/aspnetcore-runtime-10.0.10-linux-x64.tar.gz
    mkdir dotnet
    cd dotnet
    tar xf ../aspnetcore-runtime-10.0.10-linux-x64.tar.gz

Ubuntu 18.04 x64 sysroot

    cd ~
    mkdir ubuntu-18.04-x86_64_basic
    cd ubuntu-18.04-x86_64_basic
    wget http://archive.ubuntu.com/ubuntu/dists/bionic/main/binary-amd64/Packages.xz -O main-Packages.xz
    wget http://archive.ubuntu.com/ubuntu/dists/bionic/universe/binary-amd64/Packages.xz -O universe-Packages.xz
    wget \
      http://archive.ubuntu.com/ubuntu/pool/main/g/glibc/libc6_2.27-3ubuntu1_amd64.deb \
      http://archive.ubuntu.com/ubuntu/pool/main/g/glibc/libc6-dev_2.27-3ubuntu1_amd64.deb \
      http://archive.ubuntu.com/ubuntu/pool/main/g/gcc-8/libgcc1_8-20180414-1ubuntu2_amd64.deb \
      http://archive.ubuntu.com/ubuntu/pool/main/g/gcc-7/libgcc-7-dev_7.3.0-16ubuntu3_amd64.deb \
      http://archive.ubuntu.com/ubuntu/pool/main/g/gcc-8/libstdc++6_8-20180414-1ubuntu2_amd64.deb \
      http://archive.ubuntu.com/ubuntu/pool/main/g/gcc-7/libstdc++-7-dev_7.3.0-16ubuntu3_amd64.deb \
      http://archive.ubuntu.com/ubuntu/pool/main/l/linux-meta/linux-headers-generic_4.15.0.20.23_amd64.deb \
      http://archive.ubuntu.com/ubuntu/pool/main/l/linux/linux-libc-dev_4.15.0-20.21_amd64.deb \
      http://archive.ubuntu.com/ubuntu/pool/main/libs/libselinux/libselinux1_2.7-2build2_amd64.deb \
      http://archive.ubuntu.com/ubuntu/pool/main/libs/libselinux/libselinux1-dev_2.7-2build2_amd64.deb
    wget \
      http://archive.ubuntu.com/ubuntu/pool/universe/u/ust/liblttng-ust0_2.10.1-1_amd64.deb \
      http://archive.ubuntu.com/ubuntu/pool/universe/u/ust/liblttng-ust-ctl4_2.10.1-1_amd64.deb \
      http://archive.ubuntu.com/ubuntu/pool/universe/u/ust/liblttng-ust-dev_2.10.1-1_amd64.deb \
      http://archive.ubuntu.com/ubuntu/pool/main/libu/liburcu/liburcu6_0.10.1-1_amd64.deb \
      http://archive.ubuntu.com/ubuntu/pool/main/libu/liburcu/liburcu-dev_0.10.1-1_amd64.deb \
      http://archive.ubuntu.com/ubuntu/pool/main/i/icu/libicu60_60.2-3ubuntu3_amd64.deb \
      http://archive.ubuntu.com/ubuntu/pool/main/o/openssl/libssl1.1_1.1.0g-2ubuntu4_amd64.deb
    for deb in *.deb; do dpkg-deb -x "$deb" ./; done

Ubuntu 14.04 x64 sysroot

    cd ~
    mkdir ubuntu-14.04-x86_64_basic
    cd ubuntu-14.04-x86_64_basic
    wget http://archive.ubuntu.com/ubuntu/dists/trusty/main/binary-amd64/Packages.bz2 -O main-Packages.bz2
    wget \
      https://archive.ubuntu.com/ubuntu/pool/main/e/eglibc/libc6_2.19-0ubuntu6_amd64.deb \
      https://archive.ubuntu.com/ubuntu/pool/main/e/eglibc/libc6-dev_2.19-0ubuntu6_amd64.deb \
      https://archive.ubuntu.com/ubuntu/pool/main/g/gccgo-4.9/libgcc1_4.9-20140406-0ubuntu1_amd64.deb \
      https://archive.ubuntu.com/ubuntu/pool/main/g/gcc-4.8/libgcc-4.8-dev_4.8.2-19ubuntu1_amd64.deb \
      https://archive.ubuntu.com/ubuntu/pool/main/g/gcc-4.8/libstdc++6_4.8.2-19ubuntu1_amd64.deb \
      https://archive.ubuntu.com/ubuntu/pool/main/g/gcc-4.8/libstdc++-4.8-dev_4.8.2-19ubuntu1_amd64.deb \
      https://archive.ubuntu.com/ubuntu/pool/main/l/linux-meta/linux-headers-generic_3.13.0.24.28_amd64.deb \
      https://archive.ubuntu.com/ubuntu/pool/main/l/linux/linux-libc-dev_3.13.0-24.46_amd64.deb \
      https://archive.ubuntu.com/ubuntu/pool/main/libs/libselinux/libselinux1_2.2.2-1_amd64.deb \
      https://archive.ubuntu.com/ubuntu/pool/main/libs/libselinux/libselinux1-dev_2.2.2-1_amd64.deb
    for deb in *.deb; do dpkg-deb -x "$deb" ./; done

elfcmp

    https://github.com/IanusInferus/elfcmp

patchelf

    https://github.com/nixos/patchelf

## Check dependencies before patching

    cd ~/dotnet
    find . -type f -name "*.so*"
    find . -type f -name "*.so*" -exec ldd {} +


## Place elfcmp and patchelf
    
    # copy elfcmp patchelf to ~/dotnet
    cd ~/dotnet
    chmod +x elfcmp
    chmod +x patchelf

## Patch dotnet program

    cd ~/dotnet
    ./elfcmp copy --sysroot ~/ubuntu-18.04-x86_64_basic dotnet bundle
    ./elfcmp map bundle/elfcmp-reference.yaml ~/ubuntu-14.04-x86_64_basic mapping.yaml
    ./elfcmp patch --patchelf ./patchelf bundle
    mkdir lib
    cp -f bundle/dotnet ./
    cp -f bundle/lib/libstdc++.so.6 ./lib/
    cp -f bundle/lib/libgcc_s.so.1 ./lib/
    rm -rf bundle

## Patch host/fxr/10.0.10/libhostfxr.so

    cd ~/dotnet/host/fxr/10.0.10
    ~/dotnet/elfcmp copy --sysroot ~/ubuntu-18.04-x86_64_basic libhostfxr.so bundle
    ~/dotnet/elfcmp map bundle/elfcmp-reference.yaml ~/ubuntu-14.04-x86_64_basic bundle/mapping.yaml
    ~/dotnet/elfcmp patch --patchelf ~/dotnet/patchelf bundle
    cp -f bundle/libhostfxr.so ./
    cp -f bundle/libstdc++.so.6 ./
    cp -f bundle/libgcc_s.so.1 ./
    rm -rf bundle

## Compile libcompat

There is a call of memfd_create in .Net 10.0, which is not in glibc 2.19. So we need to compile a libcompat.so with gcc.
    
    cd libcompat
    ./build.sh

memfd_create requires kernel 3.17, but dotnet runtime has a fallback after the only [direct call](https://github.com/dotnet/runtime/blob/75c1187a6c4669f5b35f2e900a659b4a55f352c6/src/coreclr/minipal/Unix/doublemapping.cpp#L69).

## Patch libraries in shared/Microsoft.NETCore.App/10.0.10

    cd ~/dotnet/shared/Microsoft.NETCore.App/10.0.10

    find . -maxdepth 1 -type f -name "*.so*" -exec sh -c '
    for file; do
        name="${file##*/}"
        ~/dotnet/elfcmp copy --sysroot ~/ubuntu-18.04-x86_64_basic "$file" "bundle/$name" --system-lib-search-paths /lib/x86_64-linux-gnu:/lib64
        ~/dotnet/elfcmp map "bundle/$name/elfcmp-reference.yaml" ~/ubuntu-14.04-x86_64_basic "bundle/$name-mapping.yaml"
    done
    ' _ {} +
    ~/dotnet/elfcmp copy --sysroot ~/ubuntu-18.04-x86_64_basic createdump bundle/createdump --system-lib-search-paths /lib/x86_64-linux-gnu:/lib64
    ~/dotnet/elfcmp map bundle/createdump/elfcmp-reference.yaml ~/ubuntu-14.04-x86_64_basic bundle/createdump-mapping.yaml

    # copy *-mapping.yaml to bundle/
    # copy libcompat/libcompat.so to bundle/libcoreclr.so/

    find . -maxdepth 1 -type f -name "*.so*" -exec sh -c '
    for file; do
        name="${file##*/}"
        ~/dotnet/elfcmp check "bundle/$name/elfcmp-reference.yaml" ~/ubuntu-14.04-x86_64_basic "bundle/$name-mapping.yaml" --lib-search-paths "bundle/$name"
    done
    ' _ {} +
    ~/dotnet/elfcmp check bundle/createdump/elfcmp-reference.yaml ~/ubuntu-14.04-x86_64_basic bundle/createdump-mapping.yaml --lib-search-paths bundle/createdump

    find . -maxdepth 1 -type f -name "*.so*" -exec sh -c '
    for file; do
        name="${file##*/}"
        ~/dotnet/elfcmp patch -m "bundle/$name-mapping.yaml" --patchelf ~/dotnet/patchelf "bundle/$name/" --target-sysroot ~/ubuntu-14.04-x86_64_basic --lib-search-paths "bundle/$name"
    done
    ' _ {} +
    ~/dotnet/elfcmp patch -m bundle/createdump-mapping.yaml --patchelf ~/dotnet/patchelf bundle/createdump/ --target-sysroot ~/ubuntu-14.04-x86_64_basic --lib-search-paths bundle/createdump/

    find . -maxdepth 1 -type f -name "*.so*" -exec sh -c '
    for file; do
        name="${file##*/}"
        cp -f "bundle/$name/$name" ./
    done
    ' _ {} +
    cp -f bundle/createdump/createdump ./
    cp -rf bundle/createdump/lib ./

    cp -f bundle/libcoreclr.so/libcompat.so ./
    cp -f bundle/libcoreclr.so/libstdc++.so.6 ./
    cp -f bundle/libcoreclr.so/libgcc_s.so.1 ./
    cp -f bundle/libcoreclrtraceptprovider.so/liblttng-ust-tracepoint.so.0 ./
    cp -f bundle/libcoreclrtraceptprovider.so/liblttng-ust.so.0 ./
    cp -f bundle/libcoreclrtraceptprovider.so/liburcu-bp.so.6 ./
    cp -f bundle/libcoreclrtraceptprovider.so/liburcu-cds.so.6 ./

    # check for so with RUNPATH $ORIGIN
    find . -maxdepth 1 -type f -name "*.so*" -exec readelf -d {} +
    # check for so imports for GLIBC_2.27
    find . -maxdepth 1 -type f -name "*.so*" -exec readelf --dyn-syms --wide {} + | grep -F 2.27
    # check for so version for 2.27
    find . -maxdepth 1 -type f -name "*.so*" -exec readelf --version-info --wide {} + | grep -F 2.27

    rm -rf bundle

## Patch libssl

libssl is dynamically loaded and accessed with dlopen, so it doesn't show in readelf. The one in Ubuntu 14.04 is too old and .Net will not use it, saying missing symbol of `SSL_set_alpn_protos`, so we use the one in Ubuntu 18.04 and patch it.

    mkdir ~/dotnet/libssl
    cd ~/dotnet/libssl
    cp ~/ubuntu-18.04-x86_64_basic/usr/lib/x86_64-linux-gnu/libssl.so.1.1 ./

    ~/dotnet/elfcmp copy --sysroot ~/ubuntu-18.04-x86_64_basic libssl.so.1.1 bundle
    ~/dotnet/elfcmp map bundle/elfcmp-reference.yaml ~/ubuntu-14.04-x86_64_basic bundle/mapping.yaml
    # no missing symbols
    ~/dotnet/elfcmp patch --patchelf ~/dotnet/patchelf bundle

    cp -f bundle/libssl.so.1.1 ./
    cp -f bundle/libcrypto.so.1.1 ./
    rm -rf bundle

## Patch libicu

libicu is like libssl. The one in Ubuntu 14.04 is too old (libicu52), and .Net just don't detect it, so we use the one in Ubuntu 18.04 and patch it.

    mkdir ~/dotnet/libicu
    cd ~/dotnet/libicu
    cp ~/ubuntu-18.04-x86_64_basic/usr/lib/x86_64-linux-gnu/libicu*.60 ./

    find . -maxdepth 1 -type f -name "*.so*" -exec sh -c '
    for file; do
        name="${file##*/}"
        ~/dotnet/elfcmp copy --sysroot ~/ubuntu-18.04-x86_64_basic "$file" "bundle/$name" --system-lib-search-paths /lib/x86_64-linux-gnu:/lib64
        ~/dotnet/elfcmp map "bundle/$name/elfcmp-reference.yaml" ~/ubuntu-14.04-x86_64_basic "bundle/$name-mapping.yaml"
    done
    ' _ {} +

    # no missing symbols

    find . -maxdepth 1 -type f -name "*.so*" -exec sh -c '
    for file; do
        name="${file##*/}"
        ~/dotnet/elfcmp patch --patchelf ~/dotnet/patchelf "bundle/$name/"
    done
    ' _ {} +

    find . -maxdepth 1 -type f -name "*.so*" -exec sh -c '
    for file; do
        name="${file##*/}"
        cp -f "bundle/$name/$name" ./
    done
    ' _ {} +

    rm -rf bundle

## Final packaging

    cd ~/dotnet

    cp libssl/* ~/dotnet/shared/Microsoft.NETCore.App/10.0.10/
    rm -rf libssl

    cp libicu/* ~/dotnet/shared/Microsoft.NETCore.App/10.0.10/
    rm -rf libicu

    rm -f elfcmp patchelf
    tar -cJf ../aspnetcore-runtime-10.0.10-linux-x64-glibc2.19.tar.xz *

## Runtime requirement

The offical version requires a few [dependencies](https://learn.microsoft.com/en-us/dotnet/core/install/linux-ubuntu-install?tabs=dotnet10&pivots=os-linux-ubuntu-2404#dependencies-3). But our patched version only requires:

    apt install ca-certificates libgssapi-krb5-2 tzdata zlib1g
