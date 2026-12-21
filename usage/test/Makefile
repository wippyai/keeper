.PHONY: test test-postgres lint

WIPPY ?= wippy

test:
	$(WIPPY) test

# Uses the disposable database usage_test on 127.0.0.1:5432.
test-postgres:
	$(WIPPY) test --profile postgres

lint:
	$(WIPPY) lint --level error
