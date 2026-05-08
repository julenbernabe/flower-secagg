# syntax=docker/dockerfile:1

# Copyright Tecnalia Research && Innovation
# All Rights Reserved.


FROM flwr/superexec:1.25.0 AS secagg-superexec

WORKDIR /app

# Install required packages from local TOML
COPY pyproject.toml .
# COPY LICENSE .
RUN sed -i 's/.*flwr\[simulation\].*//' pyproject.toml \ 
   && python -m pip install -U --no-cache-dir .

ENTRYPOINT ["flower-superexec"]
