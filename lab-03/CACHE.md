Cold run: 1m 49s — https://github.com/mkobycheva/ci-cd-catshop-labs/actions/runs/50132113461
Warm run: 1m 24s — https://github.com/mkobycheva/ci-cd-catshop-labs/actions/runs/50134046752
Saving: 25s (about 23%)

Most of it came from the Docker layer cache: the build job went from 32s to 24s because the `pip install` layer was reused. The pip download cache saved only a couple of seconds in the test job, since the dependencies are few and small. The QA job is not cached (it pulls Postgres and waits for health checks) and varies by several seconds between runs; an earlier warm run (https://github.com/mkobycheva/ci-cd-catshop-labs/actions/runs/50133191762, 1m 35s) was only 12% faster because of that.