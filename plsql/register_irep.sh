#!/bin/sh
# Compiles the custom packages and registers them in the Oracle Integration Repository,
# so they show up in Integrated SOA Gateway under Human Resources > PL/SQL.
# This is the "Session Action Script" the guide (Create Custom WS.docx) refers to.
#
# Run as the applmgr OS user on the EBS application tier, from this folder,
# after sourcing the EBS environment file, for example:
#   . /u01/oracle/<SID>/apps/apps_st/appl/APPS<SID>_<host>.env
#   ./register_irep.sh                 # all packages
#   ./register_irep.sh XX_EJD_HR_PROF  # one package
#
# You'll be asked for the APPS password. Nothing is stored in this script.

set -e

# The three XX_EJD_HR_* packages back the MAF app's screens. XX_HCM_MOBILE_WS
# adds absence types, the manager worklist and approve or reject.
PKGS=${*:-"XX_EJD_HR_PROF XX_EJD_HR_SER XX_EJD_HR_ABSENCE_HSTRY XX_HCM_MOBILE_WS"}

if [ -z "$FND_TOP" ] || [ -z "$IAS_ORACLE_HOME" ]; then
  echo "Source the EBS environment file first (FND_TOP and IAS_ORACLE_HOME are not set)." >&2
  exit 1
fi

printf "APPS password: "
stty -echo; read APPS_PWD; stty echo; echo

for PKG in $PKGS; do
  echo "== ${PKG}: 1/3 Compiling the package in the APPS schema"
  sqlplus -s "apps/${APPS_PWD}" <<SQL
WHENEVER SQLERROR EXIT FAILURE
@${PKG}.pls
@${PKG}.plb
SHOW ERRORS PACKAGE ${PKG}
SHOW ERRORS PACKAGE BODY ${PKG}
EXIT
SQL

  echo "== ${PKG}: 2/3 Parsing the annotations into an iLDT file"
  $IAS_ORACLE_HOME/perl/bin/perl $FND_TOP/bin/irep_parser.pl -g -v -username=sysadmin \
    per:patch/115/sql:${PKG}.pls:12.0=${PKG}.pls

  echo "== ${PKG}: 3/3 Uploading the iLDT file to the Integration Repository"
  FNDLOAD "apps/${APPS_PWD}" 0 Y UPLOAD $FND_TOP/patch/115/import/wfirep.lct ${PKG}_pls.ildt
done

echo "Done. Log in as SYSADMIN, open Integrated SOA Gateway > Integration Repository,"
echo "find each package under Human Resources Suite > PL/SQL, then create grants,"
echo "generate the WSDL and deploy it with Username Token authentication."
