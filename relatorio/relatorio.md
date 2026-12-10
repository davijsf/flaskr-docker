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
| **Carlos** | Sistema operacional | `Versão do Python` |

**Passos realizados:**

1. Clonagem do repositório original e acesso à pasta do exemplo.
2. Criação de um ambiente virtual Python, para isolar as dependências.
3. Instalação da aplicação e das dependências com o `pip`.
4. Criação do banco de dados SQLite com o comando de inicialização da própria aplicação.
5. Execução do servidor de desenvolvimento do Flask.
6. Acesso pelo navegador em `http://localhost:5000`.

**Dificuldades e gambiarras encontradas:** [PREENCHER: conte o que deu errado, por exemplo versão do Python incompatível, `pip` não encontrado, ambiente virtual no Windows, porta em uso, ou escreva "nenhuma dificuldade relevante" se for o caso]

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

[PREENCHER: inserir a captura de tela da aplicação aberta em `http://localhost:5000`, sem qualquer indício de Docker]
![alt text](../images/runing-5000-port.png)

```markdown
![Flaskr rodando nativamente](img/flaskr-nativo.png)
```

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

**Observações do build da equipe:** [PREENCHER: tempo aproximado, tamanho da imagem (`docker images`), avisos ou erros que apareceram]

### 2.5 Comando para construir a imagem

Executado na raiz do repositório (onde está o `Dockerfile`):

```bash
docker build -t flaskr-dupla .
```

- `-t flaskr-dupla` dá um nome (tag) à imagem.
- `.` indica que o contexto de build é a pasta atual.

---

*As Etapas 3 (execução e validação) e 4 (teste em ambiente independente) serão adicionadas na continuação deste relatório.*
