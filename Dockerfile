# Imagem base, já com Python instalado
FROM python:3.12-slim
# Pasta onde a aplicação vai ficar dentro do container
WORKDIR /app
# Copia o código do Flaskr para o container
COPY app/ /app
# Instala a aplicação e o flask
RUN pip install --no-cache-dir -e .
# Cria o banco SQLite
RUN flask --app flaskr init-db
# Documenta a porta usada
EXPOSE 5000
# 0.0.0.0 permite acesso de fora do container
CMD ["flask", "--app", "flaskr", "run", "--host=0.0.0.0"]
