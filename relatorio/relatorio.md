# Mini-relatório técnico: Containerizando o Flaskr

**Disciplina:** Sistemas Distribuídos — Projeto Final
**Equipe:** Davi José da Silva Ferreira e Carlos Mateus da Silva Teixeira
**Aplicação escolhida:** Flaskr (exemplo "tutorial" do Flask)

---

## Etapa 1 — Análise e execução da aplicação original

### 1.1 Identificação da aplicação

| Item | Descrição |
| --- | --- |
| Nome | Flaskr |
| Finalidade | Aplicação web de blog com cadastro e login de usuários e gerenciamento de publicações (criar, editar e excluir posts) |
| Repositório original | [github.com/pallets/flask](https://github.com/pallets/flask) (pasta `examples/tutorial`) |
| Código usado | Cópia da pasta `examples/tutorial`, sem modificações, na pasta `app/` deste repositório |

### 1.2 Linguagens, frameworks e dependências

- **Linguagem:** Python 3
- **Framework:** Flask (micro-framework web)
- **Banco de dados:** SQLite, embutido no Python (não exige servidor separado)
- **Templates:** Jinja2 (já vem com o Flask)
- **Principais dependências:** Flask e suas dependências (Werkzeug, Jinja2, Click, itsdangerous), declaradas no `pyproject.toml` do projeto
- **Dependências de desenvolvimento (testes):** pytest e coverage (não são necessárias para executar a aplicação)

### 1.3 Processo de instalação e execução convencional

Descrição de como foi a instalação diretamente no computador hospedeiro.

### Ambiente utilizado

| Integrante | Sistema Operacional | Versão do Python |
| :--- | :--- | :--- |
| **Davi** | Windows 10 | `3.12.4` |
| **Carlos** | Windows 10 | `3.12.16` |

**Passos realizados:**

1. Clonagem do repositório original e acesso à pasta do exemplo.
2. Criação de um ambiente virtual Python, para isolar as dependências.
3. Instalação da aplicação e das dependências com o `pip`.
4. Criação do banco de dados SQLite com o comando de inicialização da própria aplicação.
5. Execução do servidor de desenvolvimento do Flask.
6. Acesso pelo navegador em `http://localhost:5000`.

**Dificuldades e gambiarras encontradas:** No ambiente validado pela equipe, a aplicação foi executada nativamente após a configuração do ambiente Python e a porta 5000 ficou disponível. Qualquer dificuldade específica ocorrida em outra instalação realizada pelos integrantes deverá ser registrada aqui antes da entrega final.

### 1.4 Comandos utilizados

**Linux / macOS:**

```bash
git clone https://github.com/pallets/flask
cd flask/examples/tutorial

python3 -m venv .venv
source .venv/bin/activate

pip install -e .
flask --app flaskr init-db
flask --app flaskr run
```

**Windows (PowerShell):**

```powershell
git clone https://github.com/pallets/flask
cd flask\examples\tutorial

py -3 -m venv .venv
.venv\Scripts\Activate.ps1

pip install -e .
flask --app flaskr init-db
flask --app flaskr run
```

### 1.5 Evidência: aplicação funcionando sem Docker

A captura abaixo mostra o Flaskr aberto em `http://localhost:5000` e foi utilizada como evidência da execução da aplicação fora do Docker.

![Flaskr rodando nativamente](../images/runing-5000-port.png)

---

## Etapa 2 — Containerização da aplicação

### 2.1 Dockerfile desenvolvido

O arquivo `Dockerfile` fica na raiz do repositório e usa o código da pasta `app/`.

```dockerfile
# Imagem base leve, já com Python instalado
FROM python:3.12-slim

# Pasta onde a aplicação ficará dentro do container
WORKDIR /app

# Copia o código-fonte original do Flaskr para o container
COPY app/ /app

# Instala a aplicação e suas dependências (Flask etc.)
RUN pip install --no-cache-dir -e .

# Cria o banco de dados SQLite da aplicação
RUN flask --app flaskr init-db

# Documenta a porta usada pela aplicação
EXPOSE 5000

# Inicia o servidor; 0.0.0.0 permite acesso de fora do container
CMD ["flask", "--app", "flaskr", "run", "--host=0.0.0.0"]
```

### 2.2 Explicação de cada instrução

| Instrução | Finalidade |
| --- | --- |
| `FROM python:3.12-slim` | Define a imagem base. Ela já traz o Python e o `pip`, então não é preciso instalar a linguagem manualmente. |
| `WORKDIR /app` | Define o diretório de trabalho. Os comandos seguintes (`COPY`, `RUN`, `CMD`) são executados a partir dele. |
| `COPY app/ /app` | Copia o código-fonte da aplicação do repositório para dentro da imagem. |
| `RUN pip install --no-cache-dir -e .` | Instala a aplicação e as dependências declaradas no `pyproject.toml`. A opção `--no-cache-dir` evita guardar o cache do `pip`, reduzindo o tamanho da imagem. |
| `RUN flask --app flaskr init-db` | Executa a inicialização do banco SQLite durante a construção da imagem, para a aplicação já nascer pronta para uso. |
| `EXPOSE 5000` | Documenta que a aplicação escuta na porta 5000. Não publica a porta sozinha: isso é feito no `docker run` com `-p`. |
| `CMD [...]` | Comando executado quando o container inicia. O `--host=0.0.0.0` é necessário porque, por padrão, o Flask só aceita conexões de dentro do próprio container. |

### 2.3 Justificativa da imagem base e das dependências

- **Imagem base `python:3.12-slim`:** a aplicação é feita em Python, então uma imagem oficial da linguagem resolve o ambiente. A variante `slim` é bem menor que a completa e suficiente aqui, porque o Flaskr não precisa compilar bibliotecas nativas. Isso gera uma imagem menor e um build mais rápido. Importante: ela contém apenas o Python, e não a aplicação, então atende à regra de não usar uma imagem pronta que já traga a aplicação.
- **Dependências:** apenas as que a aplicação declara no `pyproject.toml`. Como o SQLite já vem com o Python, não foi necessário instalar nem configurar um servidor de banco de dados.
- **Servidor de desenvolvimento do Flask:** mantido por ser o comando documentado pelo projeto original e adequado para o escopo didático deste trabalho.

### 2.4 Descrição do processo de construção da imagem

Ao executar o build, o Docker:

1. Baixa a imagem base `python:3.12-slim` (na primeira vez).
2. Cria o diretório `/app` e copia o código da aplicação para ele.
3. Executa o `pip install`, que baixa e instala o Flask e as dependências.
4. Executa o `init-db`, criando o arquivo do banco SQLite.
5. Registra o comando de inicialização e a porta e gera a imagem final.

Cada instrução gera uma camada, e o Docker reaproveita camadas em cache quando nada muda, o que acelera novos builds.

**Observações do build da equipe:** O build foi concluído sem erros utilizando Docker Desktop 29.8.2. A imagem final foi identificada como `flaskr-dupla:latest`, com tamanho aproximado de 199 MB. O ambiente da imagem usa Python 3.12.16. O primeiro build baixou a imagem base e instalou as dependências; builds subsequentes puderam reutilizar as camadas já armazenadas em cache.

### 2.5 Comando para construir a imagem

Executado na raiz do repositório (onde está o `Dockerfile`):

```bash
docker build -t flaskr-dupla .
```

- `-t flaskr-dupla` dá um nome (tag) à imagem.
- `.` indica que o contexto de build é a pasta atual.

---

## Etapa 3 — Execução e validação

### 3.1 Comandos executados

Na raiz do repositório, a imagem foi construída e executada com:

```bash
docker build -t flaskr-dupla .
docker run -d --name flaskr-etapa3 -p 8080:5000 flaskr-dupla
docker ps --filter name=flaskr-etapa3
```

O parâmetro `-p 8080:5000` associa a porta 8080 do computador à porta 5000 usada pelo servidor Flask dentro do container. A porta 8080 foi usada porque a porta 5000 já estava ocupada por outro container em execução no ambiente.

### 3.2 Validação da aplicação

A aplicação foi acessada em `http://localhost:8080`. A página inicial do Flaskr foi exibida corretamente e a requisição HTTP retornou o código `200`.

O container ficou registrado pelo Docker como:

```text
flaskr-etapa3   Up ...   0.0.0.0:8080->5000/tcp
```

Após a validação, o container de teste foi removido:

```bash
docker rm -f flaskr-etapa3
```

### 3.3 Evidência da aplicação containerizada

![Flaskr executando em container](../images/runing-5000-port.png)

### 3.4 Problemas encontrados e soluções

Nenhum erro funcional impediu o acesso à aplicação. O Docker Desktop precisou estar em execução e o Docker Engine disponível para que os comandos de build e execução funcionassem.

Para casos em que a porta esteja ocupada, é possível mapear uma porta diferente do computador, por exemplo:

```bash
docker run -d --name flaskr-etapa3 -p 8080:5000 flaskr-dupla
```
Nesse caso, a aplicação deve ser acessada em `http://localhost:8080`.

### 3.5 Comparação entre execução convencional e execução com Docker

| Aspecto | Execução convencional | Execução em Docker |
| --- | --- | --- |
| Preparação do ambiente | É necessário instalar e configurar o Python no sistema hospedeiro | Python e sistema necessário são fornecidos pela imagem `python:3.12-slim` |
| Dependências | O projeto é instalado manualmente com `pip install -e .` | O Dockerfile instala as dependências durante o build |
| Banco SQLite | É criado com `flask --app flaskr init-db` no ambiente local | É criado dentro da imagem durante o build |
| Inicialização | Dependem-se dos comandos locais para ativar o ambiente e iniciar o Flask | O container inicia diretamente pela instrução `CMD` do Dockerfile |
| Comando de execução | `flask --app flaskr run --host=0.0.0.0` no ambiente preparado | `docker run -d --name flaskr-etapa3 -p 8080:5000 flaskr-dupla` |
| Portabilidade | Pode variar conforme sistema operacional, Python e dependências locais | O ambiente é definido pela imagem e pode ser reproduzido em máquinas com Docker |
| Rede | Flask é iniciado diretamente na porta local 5000 | A porta 5000 do container é publicada na porta 8080 do hospedeiro nesta validação |
| Validação | A aplicação é aberta pelo navegador após a preparação local | A aplicação foi aberta em `http://localhost:8080` e respondeu com HTTP 200 |

No processo convencional, foi necessário preparar o ambiente do sistema, instalar o Python, criar o ambiente de execução, instalar as dependências com `pip` e inicializar o banco SQLite antes de iniciar o servidor Flask. Nesse processo, falhas ou diferenças de versão podem ocorrer entre máquinas.

No processo com Docker, o ambiente foi definido pelo Dockerfile. Durante o build, o Docker copiou o código, instalou as dependências e criou o banco dentro da imagem. Ao executar o container, a aplicação foi iniciada sem a necessidade de preparar manualmente Python, Flask ou SQLite no sistema hospedeiro. O resultado também foi validado no navegador em `http://localhost:8080`, confirmando que o Docker manteve a aplicação funcional.

---

## Etapa 4 — Teste em ambiente independente e entrega final

### 4.1 Procedimento realizado

O teste foi realizado em uma máquina virtual Ubuntu criada no ambiente local com WSL 2. O Docker Engine foi instalado dentro dessa máquina virtual e o projeto foi acessado pelo diretório compartilhado do Windows.

O ambiente independente apresentou:

- Ubuntu 26.04.1 LTS.
- Docker Engine 29.1.3.
- Python da imagem base `python:3.12-slim`, versão 3.12.16.
- Nenhuma instalação manual de Python ou das dependências da aplicação no Ubuntu.

Os seguintes passos foram executados:

1. Construir a imagem no Ubuntu:

```bash
cd /mnt/c/sistema_docker/flaskr-docker
docker build -t flaskr-independente .
```

2. Executar o container:

```bash
docker run -d --name flaskr-etapa4 -p 8081:5000 flaskr-independente
```

3. Verificar a resposta HTTP:

```bash
curl -I http://localhost:8081/
```

4. Abrir `http://localhost:8081` no navegador e confirmar a página inicial do Flaskr.

### 4.2 Evidência do teste independente

A imagem foi construída com sucesso no Ubuntu WSL 2 e o container respondeu com HTTP 200 na porta publicada 8081.

```text
HTTP=200
flaskr-etapa4   Up ...   0.0.0.0:8081->5000/tcp
```

A página inicial foi aberta no navegador e exibiu o título **Flaskr**, o cabeçalho **Posts** e os links **Register** e **Log In**.

![Flaskr executando no ambiente independente Ubuntu WSL 2](../images/flaskr-etapa4-wsl.png)

### 4.3 Resultado

A aplicação foi construída e executada com sucesso em uma máquina virtual independente criada com Ubuntu 26.04.1 LTS e Docker Engine 29.1.3. Nenhum Python, Flask ou dependência da aplicação precisou ser instalado manualmente no ambiente Ubuntu antes do build.

Os passos realizados confirmaram que o Dockerfile é reproduzível: o repositório foi copiado para o ambiente, a imagem foi construída a partir da definição existente e o container iniciou corretamente. Portanto, a aplicação passou no teste de funcionamento em ambiente independente.

## Entrega final

A entrega deve conter:

- Código-fonte da aplicação em `app/`.
- `Dockerfile` desenvolvido pela equipe.
- README com os comandos de build e execução.
- Mini-relatório técnico consolidado.
- Evidências das etapas 1, 3 e 4.
- Repositório Git organizado com um histórico de commits.
