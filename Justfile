package := 'celery_yaml'
default_test_suite := 'tests'

install:
    uv sync --group dev --extra pyramid --frozen

update:
    uv sync --group dev --extra pyramid

upgrade:
    uv sync --group dev --extra pyramid --upgrade

lint:
    uv run ruff check .

test: lint typecheck unittest

unittest test_suite=default_test_suite:
    uv run pytest -sxv {{test_suite}}

lf:
    uv run pytest -sxvvv --lf

cov test_suite=default_test_suite:
    rm -f .coverage
    rm -rf htmlcov
    uv run pytest --cov-report=html --cov={{package}} {{test_suite}}
    xdg-open htmlcov/index.html

typecheck:
    uv run ty check src/ tests/

fmt:
    uv run ruff check --fix .
    uv run ruff format src tests
    uv run ty check --fix src/ tests/

release major_minor_patch: test && changelog
    uv version --bump {{major_minor_patch}}

changelog:
    uv run python scripts/write_changelog.py
    cat CHANGELOG.md >> CHANGELOG.md.new
    rm CHANGELOG.md
    mv CHANGELOG.md.new CHANGELOG.md
    $EDITOR CHANGELOG.md

publish:
    git commit -am "Release $(uv version --short --color=never)"
    git push
    git tag "v$(uv version --short --color=never)"
    git push origin "v$(uv version --short --color=never)"

#[doc("write eggs for testing")]
write_eggs:
    #!/bin/bash
    for app in tests/dummy_packages/*; do
        pushd . > /dev/null
        cd $app && python setup.py egg_info
        popd > /dev/null
    done
