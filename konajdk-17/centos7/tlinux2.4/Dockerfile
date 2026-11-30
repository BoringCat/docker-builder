
FROM quay.io/centos/centos:7 AS centos7-env
SHELL [ "/bin/bash", "-euo", "pipefail", "-c" ]
COPY --chown=root:root yum.repos.d/CentOS-Base.repo /etc/yum.repos.d/

RUN --mount=type=cache,target=/var/cache,sharing=private set -x\
 && rm -v /etc/yum.repos.d/CentOS-Sources.repo\
 && yum install -y '@Development Tools' rpmdevtools sudo ca-certificates unzip\
 && groupadd mock\
 && useradd mockbuild -m -G mock\
 && echo "mockbuild ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/mockbuild\
 && sed -e 's/4096/unlimited/' -i /etc/security/limits.d/20-nproc.conf

COPY --chown=root:root yum.repos.d/ /etc/yum.repos.d/
ENV LANG=en_US.UTF-8 LC_CTYPE=en_US.UTF-8
USER mockbuild
WORKDIR /home/mockbuild

FROM centos7-env AS builder

# 安装源码包
ARG SOURCE_FILE=java-17-konajdk-17.0.20-1.src.rpm
ARG SOURCE_FILE_SHA256=8b74cd4f99c3b9589f8e7a2338cb6c794f719aa96b92c0dbe38eab668dbbce23
COPY sources/${SOURCE_FILE} /home/mockbuild/sources/
RUN set -xe\
 && sha256sum -c <<< "${SOURCE_FILE_SHA256} /home/mockbuild/sources/${SOURCE_FILE}"\
 && rpm -ivh /home/mockbuild/sources/${SOURCE_FILE}

ARG SPEC_FILE_NAME=TencentJDK17.spec

# 安装依赖
RUN --mount=type=cache,target=/var/cache,sharing=private set -xe\
 && sudo yum-builddep -y /home/mockbuild/rpmbuild/SPECS/${SPEC_FILE_NAME}

# 构建
RUN set -xe\
 && rpmbuild -ba /home/mockbuild/rpmbuild/SPECS/${SPEC_FILE_NAME}

FROM scratch AS exporter
COPY --from=builder /home/mockbuild/rpmbuild/RPMS /RPMS
COPY --from=builder /home/mockbuild/rpmbuild/SRPMS /SRPMS
