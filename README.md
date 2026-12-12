# Flaskr com Docker

Este repositório contém o código-fonte do Flaskr e um Dockerfile para executar a aplicação em um container Docker.

## Pré-requisitos

- Docker Desktop instalado e em execução
- Git, opcional, para obter o repositório

## Construir a imagem

Na raiz do repositório, onde está o `Dockerfile`, execute:

```bash
docker build -t flaskr-dupla .
```

## Executar o container

Para executar em primeiro plano:

```bash
docker run --name flaskr -p 5000:5000 flaskr-dupla
```

Para executar em segundo plano:

```bash
docker run -d --name flaskr -p 5000:5000 flaskr-dupla
```

A aplicação ficará disponível em:

- http://localhost:5000

## Verificar o container

```bash
docker ps
```

## Parar e remover o container

```bash
docker rm -f flaskr
```

## Remover a imagem

```bash
docker rmi flaskr-dupla
```
