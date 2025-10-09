# Usa una imagen base de Ruby con Debian
FROM ruby:3.1.1

# Establece el directorio de trabajo dentro del contenedor
WORKDIR /usr/src/app

# Instala dependencias del sistema necesarias (como las de PostgreSQL y Node.js)
RUN apt-get update -qq && \
    apt-get install -y nodejs postgresql-client

# Copia el Gemfile y el Gemfile.lock (equivalente al composer.json y composer.lock)
COPY Gemfile Gemfile.lock ./

# Instala las gemas (librerías de Ruby)
RUN bundle install

# Copia el resto del código de la aplicación
COPY . .

# Define el comando por defecto que se ejecutará al iniciar el contenedor
# (Lo sobreescribiremos con docker-compose, pero es buena práctica tenerlo)
CMD ["rails", "server", "-b", "0.0.0.0"]