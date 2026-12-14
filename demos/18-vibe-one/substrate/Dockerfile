# The substrate for demo 18: substrate.py and its one dependency, run as
# a user with no home and no shell. Built by up.sh, never pulled.
FROM python:3.13-slim
RUN pip install --no-cache-dir "psycopg[binary]==3.2.3" \
  && useradd --system --no-create-home --shell /usr/sbin/nologin substrate
COPY substrate.py /opt/substrate/substrate.py
USER substrate
EXPOSE 8090
ENTRYPOINT ["python3", "-u", "/opt/substrate/substrate.py"]
