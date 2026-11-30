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

# catch a single bird
.PHONY: bird
bird:
	@if [[ -z "$$BIRD" ]]; then \
	  echo "usage: make bird BIRD=cardinal"; \
	  exit 1; \
	fi; \
	if [[ -n "$$DEBUG" ]]; then \
	  DEBUG="--log-level debug"; \
	fi; \
	PERL5LIB=lib:local/lib/perl5:$$PERL5LIB bin/bird-bot  \
	  $$DEBUG -a birds.json --bird "$$BIRD" --overwrite

# recreates birds.json from birds.txt
# $$MAX_BIRDS, $$SLEEP are governors so we don't throttled
$(AUTOCOMPLETE): birds.txt
	@if [[ -n "$$MAX_BIRDS" ]]; then \
	  MAX_BIRDS_OPTION="-m $$MAX_BIRDS"; \
	fi; \
	if [[ -z "$$SLEEP" ]]; then \
	  SLEEP=2; \
	fi; \
	if [[ -n "$$DEBUG" ]]; then \
	  DEBUG="--log-level debug"; \
	fi; \
	PERL5LIB=lib:local/lib/perl5:$PERL5LIB bin/bird-bot \
	  $$DEBUG $$SLEEP -a $@ $$MAX_BIRDS_OPTION --sleep-time "$$SLEEP" --overwrite --manifest $<

CLEANFILES += autocomplete-example.tar.gz

realclean:
	rm -f autocomplete-example.zip birds.json
	rm -f images/*.png
	rm -f images/jpg/*.jpg
