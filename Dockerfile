# syntax=docker/dockerfile:1
FROM ghcr.io/linuxserver/baseimage-selkies:arch

# set version label
ARG BUILD_DATE
ARG VERSION
LABEL build_version="Linuxserver.io version:- ${VERSION} Build-date:- ${BUILD_DATE}"
LABEL maintainer="thelamer"

# title
ENV TITLE="LM Studio" \
    PIXELFLUX_WAYLAND=true \
    QT_QPA_PLATFORMTHEME=kde

RUN \
  echo "**** add icon ****" && \
  curl -o \
    /usr/share/selkies/www/icon.png \
    https://raw.githubusercontent.com/linuxserver/docker-templates/master/linuxserver.io/img/lmstudio-logo.png && \
  echo "**** install packages ****" && \
  pacman -Sy --noconfirm --needed --overwrite '/usr/share/wallpapers/*' \
    ansible \
    argon2 \
    aurorae \
    cargo \
    chromium \
    cmake \
    code \
    cuda \
    discover \
    dolphin \
    git \
    kate \
    kde-cli-tools \
    kdialog \
    konsole \
    kvantum \
    mariadb \
    nano \
    nodejs \
    npm \
    opentofu \
    packagekit \
    papirus-icon-theme \
    pipewire \
    plasma-desktop \
    python-virtualenv \
    rsync \
    tmux \
    typescript \
    vim \
    vulkan-headers \
    wireplumber \
    xdg-desktop-portal \
    xdg-desktop-portal-kde \
    xdg-user-dirs \
    xorg-xhost \
    xorg-xwayland \
    xsettingsd && \
  cargo install \
    wl-clipboard-rs-tools && \
  echo "**** install lm studio ****" && \
  cd /tmp && \
  mkdir /opt/lm-studio && \
  curl -o \
    /tmp/lm.app -L \
    "https://lmstudio.ai/download/latest/linux/x64?format=AppImage" && \
  chmod +x /tmp/lm.app && \
  ./lm.app --appimage-extract && \
  mv squashfs-root/* /opt/lm-studio/ && \
  curl -fsSL https://lmstudio.ai/install.sh | HOME=/opt/lm-studio bash && \
  chmod -R o+rX /opt/lm-studio && \
  find /opt/lm-studio -type d -exec chmod 755 {} + && \
  cp \
    /opt/lm-studio/usr/share/icons/hicolor/512x512/apps/lm-studio.png \
    /usr/share/icons/hicolor/512x512/apps/lm-studio.png && \
  sed -i \
    's#^Exec=.*#Exec=/usr/bin/lm-studio#g' \
    /opt/lm-studio/ai.elementlabs.lmstudio.desktop && \
  cp \
    /opt/lm-studio/ai.elementlabs.lmstudio.desktop \
    /usr/share/applications/lm-studio.desktop && \
  echo "**** install npm AI tools ****" && \
  npm install -g \
    --allow-scripts=@opencode/cli \
    @lmstudio/sdk \
    @opencode/cli \
    cline \
    openclaw@latest && \
  rm -rf \
    /usr/lib/node_modules/@opencode/cli/node_modules/@opencode/cli-linux-* && \
  echo "**** install pip AI tools ****" && \
  python -m pip install \
    aider-install \
    lmstudio && \
  echo "**** replace wl-clipboard with rust ****" && \
  mv \
    /config/.cargo/bin/wl-* \
    /usr/bin/ && \
  echo "**** application tweaks ****" && \
  mv \
    /usr/bin/chromium \
    /usr/bin/chromium-real && \
  mv \
    /usr/bin/code-oss \
    /usr/bin/code-oss-real && \
  setcap -r \
    /usr/sbin/kwin_wayland && \
  rm -f \
    /usr/share/dbus-1/system-services/org.freedesktop.UDisks2.service && \
  echo "**** cleanup ****" && \
  rm -rf \
    /config/.cache \
    /config/.cargo \
    /config/.config \
    /config/.npm \
    /config/.openclaw \
    /tmp/* \
    /var/cache/pacman/pkg/* \
    /var/lib/pacman/sync/*

# add local files
COPY /root /
COPY --from=ghcr.io/linuxserver/selkies-layers:amd64-arch-kwin / /

# ports and volumes
EXPOSE 3001

VOLUME /config
