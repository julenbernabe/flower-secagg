# Despliegue de Flower con Secure Aggregation

Este repositorio permite desplegar localmente una arquitectura completa de M3Suite mediante Docker, consistente en:

- Un SuperLink
- Dos SuperNodes
- Una ServerApp
- Dos ClientApps

Recuérdese que la arquitectura propuesta por el propio Flower es la siguiente:

![Flower Architecture](./doc/flower-arch.png)

## Requisitos del Sistema

Se exige tener previamente:

- Sistema Operativo Linux
- Python 3.10 o superior
- Docker

## Instalación

En primer lugar, crea un *virtual environment* para encapsular todas las instalaciones que hagamos dentro del mismo:

```bash
virtualenv .venv
source .venv/bin/activate
pip install flwr==1.25.0
```

También tendrás que generar todos los certificados necesarios para que todas las componentes se autentiquen entre ellas. Para ello, ejecuta:

```bash
./generate_cert.sh
./generate_auth_keys.sh
chmod 644 certificates/server.key keys/client_credentials_1 keys/client_credentials_2
```

>**IMPORTANTE:** En un caso realista, estos certificados habría que generarlos de forma  separada, no todos desde la misma máquina.

Finalmente, creamos la imagen Docker en la que van a basarse nuestras ServerApp y ClientApps. La imagen Docker de los Clientes y el Server de Flower se instancia a través de SuperExec (instancia que engloba ambos tipos). Por ejemplo, si queremos desplegar un Server y dos Clients, crearíamos tres contenedores SuperExec. Creamos nuestro propio SuperExec que instalará el material necesario a partir del archivo [`pyproject.toml`](./pyproject.toml):

```bash
docker build -t secagg-superexec:0.0.1 --target secagg-superexec .
```

>**NOTA:** Este comando puede tardar unos cuantos minutos.

## Despliegue

Una vez realizados los anteriores pasos, ya podemos desplegar nuestras componentes:

```bash
docker compose up -d
./register_certs.sh
```

>**NOTA:** El segundo comando habilita los certificados generados anteriormente dentro del despliegue realizado.

## Ejecución

```bash
flwr run . local-deployment --stream
```