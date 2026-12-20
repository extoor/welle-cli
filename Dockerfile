# welle-cli (github.com/AlbrechtL/welle.io: DAB / DAB+ receiver, command line and web interface) built from the
# upstream release in ./src (fetch-upstream.sh). Differences from upstream (upstream/Dockerfile):
#   - only welle-cli (no Qt GUI), on Alpine pinned by digest instead of an unpinned clone of the default branch;
#   - inputs: rtl_tcp and IQ files only (no librtlsdr, SoapySDR, Airspy, ALSA, PulseAudio): the receiver stays with
#     an rtl_tcp server, so this image needs no USB device;
#   - hardened compiler and linker flags, stripped; CMAKE_POLICY_VERSION_MINIMUM=3.5 because CMake 4 refuses the
#     cmake_minimum_required(VERSION 3.2) of welle.io 2.7;
#   - runs on gcr.io/distroless/static-debian13:nonroot with the binary and the shared libraries it needs (musl,
#     libstdc++, faad2, mpg123, lame, fftw) copied in: no shell, no package manager, 65532:65532, read-only root works.
# The build context is the repository root; the upstream sources are in ./src.

FROM docker.io/library/alpine:3.25.1@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e AS build
RUN apk add --no-cache build-base cmake samurai faad2-dev fftw-dev lame-dev mpg123-dev xxd
ENV CFLAGS="-O2 -pipe -fstack-protector-strong -fstack-clash-protection -D_FORTIFY_SOURCE=2 -Wformat -Werror=format-security"
WORKDIR /src
COPY src/ ./
ARG WELLE_VERSION
RUN test -n "$WELLE_VERSION" \
    && cmake -B build -G Ninja -Wno-dev -DCMAKE_BUILD_TYPE=Release -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
         -DGIT_DESCRIBE="v$WELLE_VERSION" \
         -DBUILD_WELLE_IO=OFF -DBUILD_WELLE_CLI=ON -DRTLSDR=OFF -DAIRSPY=OFF -DSOAPYSDR=OFF -DFLAC=OFF \
         -DCMAKE_C_FLAGS="$CFLAGS" -DCMAKE_CXX_FLAGS="$CFLAGS" -DCMAKE_EXE_LINKER_FLAGS="-Wl,-z,relro,-z,now,-z,stack-size=8388608" \
    && cmake --build build \
    && strip build/welle-cli
# root file system for the runtime image: the binary and every shared object ldd lists (the musl loader included).
# Everything goes under /usr/lib: in distroless /lib is a symlink to usr/lib, so /lib/ld-musl-*.so.1 (the ELF
# interpreter) still resolves, and a /lib directory would not copy over that symlink.
RUN mkdir -p /out/usr/bin /out/usr/lib \
    && cp build/welle-cli /out/usr/bin/ \
    && ldd build/welle-cli | awk '{ p = ($2 == "=>") ? $3 : $1 } p ~ /^\// { print p }' | sort -u \
       | while read -r lib; do cp -L "$lib" "/out/usr/lib/$(basename "$lib")" || exit 1; done \
    && find /out -type f | sort

FROM gcr.io/distroless/static-debian13:nonroot@sha256:8ce6dd87e9823c5b48dcfb2c8604714ccb351ce59607327bcc4957448da279b5
COPY --from=build /out/ /
COPY --from=build /src/COPYING /usr/share/doc/welle.io/COPYING
USER 65532:65532
ENTRYPOINT ["/usr/bin/welle-cli"]
CMD ["-h"]
