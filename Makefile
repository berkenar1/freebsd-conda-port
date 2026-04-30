PORTNAME=	conda
DISTVERSION=	26.3.2
CATEGORIES=	sysutils python
PKGNAMEPREFIX=	${PYTHON_PKGNAMEPREFIX}

MAINTAINER=	berke.nar@proton.me
COMMENT=	Python distribution for AI
WWW=		https://github.com/conda/conda

LICENSE=	BSD3CLAUSE
LICENSE_FILE=	${WRKSRC}/LICENSE

BUILD_DEPENDS=	${PYTHON_PKGNAMEPREFIX}hatchling>0:devel/py-hatchling@${PY_FLAVOR} \
		${PYTHON_PKGNAMEPREFIX}hatch-vcs>0:devel/py-hatch-vcs@${PY_FLAVOR}
RUN_DEPENDS=	${PYTHON_PKGNAMEPREFIX}requests>=2.28.0:www/py-requests@${PY_FLAVOR} \
		${PYTHON_PKGNAMEPREFIX}ruamel.yaml>=0.11.14:devel/py-ruamel.yaml@${PY_FLAVOR} \
		${PYTHON_PKGNAMEPREFIX}tqdm>=4.22.0:misc/py-tqdm@${PY_FLAVOR} \
		${PYTHON_PKGNAMEPREFIX}pycosat>=0.6.3:math/py-pycosat@${PY_FLAVOR} \
		${PYTHON_PKGNAMEPREFIX}boltons>=23.0.0:devel/py-boltons@${PY_FLAVOR} \
		${PYTHON_PKGNAMEPREFIX}jsonpatch>=1.32:devel/py-jsonpatch@${PY_FLAVOR} \
		${PYTHON_PKGNAMEPREFIX}packaging>=23.0:devel/py-packaging@${PY_FLAVOR} \
		${PYTHON_PKGNAMEPREFIX}pluggy>=1.0.0:devel/py-pluggy@${PY_FLAVOR} \
		${PYTHON_PKGNAMEPREFIX}truststore>=0.8.0:security/py-truststore@${PY_FLAVOR} \
		${PYTHON_PKGNAMEPREFIX}frozendict>=2.4.2:devel/py-frozendict@${PY_FLAVOR} \
		${PYTHON_PKGNAMEPREFIX}zstandard>=0.15:archivers/py-zstandard@${PY_FLAVOR}

USES=		python
USE_GITHUB=	yes
GH_ACCOUNT=	conda
USE_PYTHON=	autoplist concurrent pep517

NO_ARCH=	yes

OPTIONS_DEFINE=		XONSH
XONSH_DESC=		xonsh shell integration for conda

XONSH_RUN_DEPENDS=	${PYTHON_PKGNAMEPREFIX}xonsh>0:shells/xonsh@${PY_FLAVOR}

post-patch:
	@${REINPLACE_CMD} -i '' -e 's|/bin/python|/bin/python3|g' \
		${WRKSRC}/conda/base/context.py \
		${WRKSRC}/conda/cli/main_package.py \
		${WRKSRC}/conda/core/link.py \
		${WRKSRC}/conda/core/initialize.py
	@${REINPLACE_CMD} -e 's|"osx-64",|"osx-64",\n    "freebsd-64",|' \
		${WRKSRC}/conda/base/constants.py
	@${REINPLACE_CMD} -e 's|windows = "windows"|windows = "windows"\n    freebsd = "freebsd"|' \
		-e 's|Platform.windows: ("win-32", "win-64", "win-arm64"),|Platform.windows: ("win-32", "win-64", "win-arm64"),\n        Platform.freebsd: ("freebsd-64",),|' \
		${WRKSRC}/conda/models/enums.py
	@${REINPLACE_CMD} -e 's|"darwin": "osx",|"darwin": "osx",\n    "freebsd": "freebsd",\n    "freebsd14": "freebsd",\n    "freebsd15": "freebsd",|' \
		${WRKSRC}/conda/base/context.py
	@${REINPLACE_CMD} -e 's|on_linux = |on_freebsd = bool(sys.platform.startswith("freebsd"))\non_linux = |' \
		${WRKSRC}/conda/common/compat.py
	@${REINPLACE_CMD} -e 's|python_path = join(conda_prefix, get_python_short_path())|python_path = join(conda_prefix, get_python_short_path())\n        if not isfile(python_path):\n            python_path = sys.executable|' \
		${WRKSRC}/conda/core/initialize.py

post-install:
	${REINPLACE_CMD} -e '1s|.*|#!${PYTHON_CMD}|' \
		${STAGEDIR}${PREFIX}/bin/conda

XONSH_post-install:
	${MKDIR} ${STAGEDIR}${PYTHON_SITELIBDIR}/xontrib
	${INSTALL_DATA} ${WRKSRC}/conda/shell/conda.xsh \
		${STAGEDIR}${PYTHON_SITELIBDIR}/xontrib/conda.xsh

.include <bsd.port.mk>
