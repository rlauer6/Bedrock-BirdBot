#-*- mode: makefile; -*-

IMAGES = $(wildcard images/*.png)

.PHONY: dist
dist: autocomplete-example.zip

DIR_LIST = \
	html/birds \
	html/javascript \
	html/css \
        html/img \
        bedrock/autocomplete

autocomplete-example.zip: index.roc birds.json birds.css autocomplete.js
	install_dir=$$(mktemp -d); trap 'rm -rf $$install_dir' EXIT; \
	for d in $(DIR_LIST); do \
	  mkdir -p $$a; \
	done; \
	cp index.roc $$install_dir/html; \
	cp birds.json $$install_dir/bedrock/autocomplete; \
	cp birds.css $$install_dir$/html/css; \
	cp autocomplete.js $$install_dir/htm/javascript; \
	(cd $$install_dir && zip -r - .) >$@

.PHONY: bird
bird:
	if [[ -n "$$BIRD" ]]; then \
	  BIRD_OPTION="--bird $$BIRD"; \
	else \
	  echo "SET BIRD first"; \
	  exit 1; \
	fi; \
	if [[ -n "$$DEBUG" ]]; then \
	  DEBUG="--log-level debug"; \
	if; \
	if [[ -n "$$SLEEP" ]]; then \
	  SLEEP="--sleep-time $$SLEEP"; \
	fi; \
	PERL5LIB=lib:local/lib/perl5:$PERL5LIB bin/bird-bot  \
	  $$SLEEP $$DEBUG -a birds.json $$BIRD_OPTION --overwrite

$(AUTOCOMPLETE): birds.txt
	if [[ -n "$$MAX_BIRDS" ]]; then \
	  MAX_BIRDS_OPTION="-m $$MAX_BIRDS"; \
	fi; \
	if [[ -n "$$BIRD" ]]; then \
	  BIRD_OPTION="--bird $$BIRD"; \
	fi; \
	if [[ -n "$$SLEEP" ]]; then \
	  SLEEP="--sleep-time $$SLEEP"; \
	fi; \
	PERL5LIB=lib:local/lib/perl5:$PERL5LIB bin/bird-bot \
	  $$SLEEP -a $@ $$MAX_BIRDS_OPTION $$BIRD_OPTION --overwrite --manifest $<

CLEANFILES += autocomplete-example.tar.gz

realclean:
	rm -f autocomplete-example.zip birds.json
	rm -f images/*.png
	rm -f images/jpg/*.jpg
