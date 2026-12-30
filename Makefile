.PHONY: check check-sh

check:
	powershell -NoLogo -NoProfile -File scripts/check.ps1

check-sh:
	bash scripts/check.sh
