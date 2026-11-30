FROM quay.io/centos/centos:7 AS centos7-env
SHELL [ "/bin/bash", "-euo", "pipefail", "-c" ]
COPY --chown=root:root yum.repos.d/ /etc/yum.repos.d/

RUN --mount=type=cache,target=/var/cache,sharing=private set -x\
 && yum --disablerepo=epel install -y '@Development Tools' rpmdevtools sudo ca-certificates unzip wget curl vim epel-release\
 && groupadd mock\
 && useradd mockbuild -m -G mock\
 && echo "mockbuild ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/mockbuild\
 && sudo -u mockbuild -i 'rpmdev-setuptree'

USER mockbuild
WORKDIR /home/mockbuild

FROM centos7-env AS builder

# 安装依赖
RUN --mount=type=cache,target=/var/cache,sharing=private set -x\
 && sudo yum install -y python-devel

# 安装源码包
ARG SOURCE_FILE=javapackages-tools-5.3.0-2.module_el8.0.0+30+832da3a1.src.rpm
ARG SOURCE_FILE_SHA256=e36520b67f232571c84a007abc3d60cc0ebf9f8809c9a0d27b9841eada0263eb
RUN set -x\
 && sha256sum -c <<< "${SOURCE_FILE_SHA256} /home/mockbuild/sources/${SOURCE_FILE}"\
 && rpm -ivh /home/mockbuild/sources/${SOURCE_FILE}

# 安装依赖
RUN --mount=type=cache,target=/var/cache,sharing=private set -x\
 && sudo yum-builddep -y ~/rpmbuild/SPECS/javapackages-tools.spec

COPY ignore-python-tmpfile.patch /home/mockbuild/ignore-python-tmpfile.patch

# 构建
RUN set -x\
 && patch -d ~/rpmbuild/SPECS/ -p1 -i ~/ignore-python-tmpfile.patch\
 && rpmbuild -ba ~/rpmbuild/SPECS/javapackages-tools.spec

FROM scratch AS exporter
COPY --from=builder /home/mockbuild/rpmbuild/RPMS /RPMS
COPY --from=builder /home/mockbuild/rpmbuild/SRPMS /SRPMS
