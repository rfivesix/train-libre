FROM debian:trixie-slim
RUN apt-get update -qq && apt-get install -y --no-install-recommends fdroidserver apksigner git curl ca-certificates
WORKDIR /review
# Keep category icons, translations and definitions at the same revision.
ARG FDROIDDATA=2af9eac9f11e6c77352df2dae512b46a27482a25
RUN set -eu; \
    mkdir metadata srclibs; \
    curl -fsSL --retry 3 "https://gitlab.com/api/v4/projects/36528/repository/archive.tar.gz?sha=${FDROIDDATA}&path=config" -o /tmp/config.tar.gz; \
    tar -xzf /tmp/config.tar.gz --strip-components=1; \
    curl -fsSL --retry 3 "https://gitlab.com/fdroid/fdroiddata/-/raw/${FDROIDDATA}/srclibs/flutter.yml" -o srclibs/flutter.yml; \
    rm /tmp/config.tar.gz
RUN apt-get install -y --no-install-recommends dexdump && fdroid scanner --refresh
