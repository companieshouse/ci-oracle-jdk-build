FROM 416670754337.dkr.ecr.eu-west-2.amazonaws.com/ci-base-build:1.0.3

ARG ANT_VERSION=1.10.16
ARG IVY_VERSION=2.5.3
ARG JDK_VERSION=21.0.9

SHELL ["/bin/bash", "-c"]

RUN dnf update -y && \
    dnf clean all

RUN if [[ "$(arch)" == "x86_64" ]]; then jdk_arch="x64"; else jdk_arch="$(arch)"; fi && \
    curl -ksL "https://download.oracle.com/java/21/archive/jdk-${JDK_VERSION}_linux-${jdk_arch}_bin.rpm" \
        -o "/tmp/jdk-${JDK_VERSION}_linux-${jdk_arch}_bin.rpm" && \
    dnf -y install "/tmp/jdk-${JDK_VERSION}_linux-${jdk_arch}_bin.rpm" && \
    dnf clean all && \
    rm "/tmp/jdk-${JDK_VERSION}_linux-${jdk_arch}_bin.rpm"

ENV JAVA_HOME="/etc/alternatives/java_jdk_21_oracle"

COPY resources/ /usr/local/bin/

RUN curl -ksL "https://downloads.apache.org/ant/binaries/apache-ant-${ANT_VERSION}-bin.tar.gz" \
        -o "/tmp/apache-ant-${ANT_VERSION}-bin.tar.gz" && \
    curl -ksL "https://downloads.apache.org/ant/binaries/apache-ant-${ANT_VERSION}-bin.tar.gz.sha512" \
        -o "/tmp/apache-ant-${ANT_VERSION}-bin.tar.gz.sha512" && \
    curl -ksL "https://downloads.apache.org/ant/ivy/${IVY_VERSION}/apache-ivy-${IVY_VERSION}-bin.tar.gz" \
        -o "/tmp/apache-ivy-${IVY_VERSION}-bin.tar.gz" && \
    curl -ksL "https://downloads.apache.org/ant/ivy/${IVY_VERSION}/apache-ivy-${IVY_VERSION}-bin.tar.gz.sha512" \
        -o "/tmp/apache-ivy-${IVY_VERSION}-bin.tar.gz.sha512" && \
    validate-sha512sums "/tmp/apache-ant-${ANT_VERSION}-bin.tar.gz /tmp/apache-ivy-${IVY_VERSION}-bin.tar.gz"

RUN mkdir -p /opt/ant && \
    tar -zxf "/tmp/apache-ant-${ANT_VERSION}-bin.tar.gz" -C /opt/ant --strip-components=1 && \
    tar -zxf "/tmp/apache-ivy-${IVY_VERSION}-bin.tar.gz" -C /opt/ant/lib "apache-ivy-${IVY_VERSION}/ivy-${IVY_VERSION}.jar" --strip-components=1 && \
    rm "/tmp/apache-ant-${ANT_VERSION}-bin.tar.gz" "/tmp/apache-ivy-${IVY_VERSION}-bin.tar.gz" "/usr/local/bin/validate-sha512sums"

ENV ANT_HOME="/opt/ant"
ENV PATH="${PATH}:/opt/ant/bin"
