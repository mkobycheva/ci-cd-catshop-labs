Cold run: 1m 49s — https://github.com/mkobycheva/ci-cd-catshop-labs/actions/runs/50132113461
Warm run: 1m 35s — https://github.com/mkobycheva/ci-cd-catshop-labs/actions/runs/50133191762
Saving: 14s (about 13%)

Most of it came from the Docker layer cache: the build job went from 32s to 23s because the `pip install` layer was reused. The pip download cache saved only about 2s in the test job, since the dependencies are few and small.
