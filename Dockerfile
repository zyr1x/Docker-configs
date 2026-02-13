FROM debian:12-slim

# --- Базовые пакеты ---
RUN apt-get update && apt-get install -y \
    locales wget curl gnupg tmux ca-certificates software-properties-common \
    && apt-get clean

# --- Локаль и таймзона ---
RUN locale-gen ru_RU.UTF-8
ENV LANG=ru_RU.UTF-8
ENV LANGUAGE=ru_RU.UTF-8
ENV LC_ALL=ru_RU.UTF-8

RUN ln -snf /usr/share/zoneinfo/Europe/Moscow /etc/localtime && echo "Europe/Moscow" > /etc/timezone

# Temurin 17 JDK
RUN apt-get update && apt-get install -y openjdk-17-jdk && apt-get clean

# JAVA 23 от Oracle
WORKDIR /usr/lib/jvm
RUN wget https://download.oracle.com/java/23/archive/jdk-23.0.2_linux-x64_bin.deb && \
    dpkg -i jdk-23.0.2_linux-x64_bin.deb || apt-get install -y -f && \
    rm jdk-23.0.2_linux-x64_bin.deb

ENV JAVA17_HOME=/usr/lib/jvm/java-17-openjdk-amd64
ENV JAVA23_HOME=/usr/lib/jvm/jdk-23.0.2-oracle-x64

# --- Регистрируем все версии ---
RUN update-alternatives --install /usr/bin/java java ${JAVA17_HOME}/bin/java 1 && \
    update-alternatives --install /usr/bin/java java ${JAVA23_HOME}/bin/java 2 && \
    update-alternatives --set java ${JAVA23_HOME}/bin/java

# --- Алиасы ---
RUN ln -sf ${JAVA17_HOME}/bin/java /usr/bin/java17 && \
    ln -sf ${JAVA23_HOME}/bin/java /usr/bin/java23

# --- По умолчанию Java 23 ---
RUN update-alternatives --set java ${JAVA23_HOME}/bin/java

# --- Проверка ---
RUN java -version

# --- Minecraft сервер ---
WORKDIR /opt/minecraft
COPY start-server.sh /opt/minecraft/start-server.sh
RUN chmod +x /opt/minecraft/start-server.sh

ENTRYPOINT ["/opt/minecraft/start-server.sh"]
