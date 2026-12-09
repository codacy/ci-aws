FROM codacy/ci-base:3.0.5

LABEL maintainer="Codacy <team@codacy.com>"

ENV PACKER_VERSION=1.3.2
ENV TERRAFORM_VERSION=1.1.9
ENV PACKER_SHA256SUM=5e51808299135fee7a2e664b09f401b5712b5ef18bd4bad5bc50f4dcd8b149a1
# Bumping helm minor version is a breaking change
ENV HELM_VERSION=v3.10.2
ENV HELM_SSM_VERSION=3.3.0
ENV HELM_PUSH_VERSION=0.10.3

ENV KUBECTL_VERSION=v1.35.10
ENV M4_VERSION=1.4.19-r3

ENV PYTHON3_VERSION=3.12.13-r0
ENV YQ_VERSION=4.44.1-r2
ENV PY3PIP_VERSION=24.0-r2
ENV SETUPTOOLS_VERSION=70.2.0

ENV SOPS_VERSION=3.12.2
ENV SSM_PARAMETER_MANAGER_VERSION=0.2.4

# Alpine's Python 3.12 is marked "externally managed" (PEP 668); allow system-wide pip installs
ENV PIP_BREAK_SYSTEM_PACKAGES=1

COPY requirements.pip .
COPY ./scripts /scripts

RUN apk add "sops~${SOPS_VERSION}" --no-cache --repository https://dl-3.alpinelinux.org/alpine/edge/community/ && \
    apk add --no-cache "python3=${PYTHON3_VERSION}" "m4=${M4_VERSION}" "py3-pip=${PY3PIP_VERSION}" "yq-go=${YQ_VERSION}" && \
    pip3 --no-cache-dir install --upgrade wheel==0.47.0 setuptools==${SETUPTOOLS_VERSION} --ignore-installed && \
    pip3 --no-cache-dir install --upgrade --no-build-isolation awscli==1.44.87 botocore==1.42.97 sceptre==4.5.3 aws-amicleaner==0.2.2 pyyaml==6.0.3 && \
    pip3 --no-cache-dir install -r requirements.pip --ignore-installed && \
    curl -fsSLO https://releases.hashicorp.com/packer/${PACKER_VERSION}/packer_${PACKER_VERSION}_linux_amd64.zip && \
    curl -fsSLO https://releases.hashicorp.com/packer/${PACKER_VERSION}/packer_${PACKER_VERSION}_SHA256SUMS && \
    curl -fsSLO https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_amd64.zip && \
    curl -fsSLO https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_SHA256SUMS && \
    sed -i '/.*linux_amd64.zip/!d' packer_${PACKER_VERSION}_SHA256SUMS && \
    sha256sum -cs packer_${PACKER_VERSION}_SHA256SUMS && \
    unzip packer_${PACKER_VERSION}_linux_amd64.zip -d /bin && \
    sed -i '/.*linux_amd64.zip/!d' terraform_${TERRAFORM_VERSION}_SHA256SUMS && \
    sha256sum -cs terraform_${TERRAFORM_VERSION}_SHA256SUMS && \
    unzip terraform_${TERRAFORM_VERSION}_linux_amd64.zip -d /bin && \
    curl -fsSL "https://get.helm.sh/helm-${HELM_VERSION}-linux-amd64.tar.gz" | tar -zxf - && \
    mv linux-amd64/helm /usr/local/bin/helm && \
    chmod +x /usr/local/bin/helm && \
    helm plugin install https://github.com/chartmuseum/helm-push --version ${HELM_PUSH_VERSION} && \
    rm -rf ~/.local/share/helm/plugins/helm-push/releases ~/.cache/helm && \
    wget "https://github.com/codacy/helm-ssm/releases/download/${HELM_SSM_VERSION}/helm-ssm-linux.tgz" && \
    mkdir ./helm-ssm && tar -xzf helm-ssm-linux.tgz -C ./helm-ssm && mv helm-ssm ~/.local/share/helm/plugins/ && \
    curl -fsSLo /usr/local/bin/kubectl "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/amd64/kubectl" && \
    chmod +x /usr/local/bin/kubectl && \
    curl -fsSLo /usr/local/bin/aws-iam-authenticator "https://amazon-eks.s3-us-west-2.amazonaws.com/1.11.5/2018-12-06/bin/linux/amd64/aws-iam-authenticator" && \
    chmod +x /usr/local/bin/aws-iam-authenticator && \
    curl -fsSL https://github.com/codacy/ssm-parameter-manager/releases/download/${SSM_PARAMETER_MANAGER_VERSION}/ssm-parameter-manager_linux_amd64 -o /usr/local/bin/ssm-parameter-manager && \
    chmod +x /usr/local/bin/ssm-parameter-manager && \
    rm -rf /var/cache/apk/* && \
    rm -rf -- *
