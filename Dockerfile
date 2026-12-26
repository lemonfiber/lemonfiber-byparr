# Byparr, asking for nothing outside at start and no longer counting its browser's launches:
# quiet.patch, applied with git apply, fails this build wherever Byparr's code no longer fits
# it, and quiet.sh fails it wherever the browser would ask again for what the patch turns
# off. The health check asks Byparr itself, not google.com. NOTICE.md tells what is changed,
# in the image beside Byparr.

FROM ghcr.io/thephaseless/byparr:3.1.1@sha256:c66fa161187b8fa527bfad7eefa2647ea1c553f77df68cbffd6fe83366d1787b AS patched
USER root
COPY quiet.patch quiet.sh /
RUN git apply --verbose /quiet.patch
RUN sh /quiet.sh /app /cache

FROM ghcr.io/thephaseless/byparr:3.1.1@sha256:c66fa161187b8fa527bfad7eefa2647ea1c553f77df68cbffd6fe83366d1787b
COPY --from=patched /app/src/utils.py /app/src/utils.py
COPY NOTICE.md /app/NOTICE.md
HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 CMD curl -fsS -o /dev/null "http://127.0.0.1:${PORT}/openapi.json"
USER 1000
