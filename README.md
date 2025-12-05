
# contratosjus

Instruções para configurar e executar este projeto em um ambiente Ubuntu (WSL recomendado).

Este README cobre os passos básicos para instalar dependências do sistema, instalar Ruby (via rbenv), configurar PostgreSQL, instalar gems e rodar a aplicação em desenvolvimento.

Observação rápida
- O projeto usa Ruby (veja `.ruby-version`, recomendado 3.4.7).
- Banco: PostgreSQL (configurado em `config/database.yml`).
- Scripts úteis: `bin/setup`, `bin/dev`, `bin/rails`.

Sumário
- Pré-requisitos
- Instalação em Ubuntu / WSL (passo-a-passo)
- Variáveis de ambiente úteis
- Rodando a aplicação
- Alternativa: Docker
- Resolução de problemas comuns

Pré-requisitos
- WSL2 com uma distribuição Ubuntu (recomendado) ou uma máquina Ubuntu.
- Git e acesso à internet para baixar gems e dependências.

Instalação (Ubuntu / WSL)

1) Atualizar o sistema e instalar dependências de compilação

```bash
sudo apt update
sudo apt upgrade -y
sudo apt install -y build-essential libssl-dev libreadline-dev zlib1g-dev \
	libyaml-dev libsqlite3-dev libxml2-dev libxslt1-dev libcurl4-openssl-dev \
	pkg-config git curl libpq-dev
```

Esses pacotes fornecem headers/libraries necessários para compilar gems nativas (por exemplo `psych`, `pg`).

2) Instalar PostgreSQL (server + client)

```bash
sudo apt install -y postgresql postgresql-contrib
sudo service postgresql start

# criar um role com o mesmo nome do usuário WSL (facilita permissões)
sudo -u postgres createuser --superuser $USER || true
# criar os bancos de desenvolvimento e teste
sudo -u postgres createdb contratosjus_development || true
sudo -u postgres createdb contratosjus_test || true
```

## Observação sobre usuário do banco

Este projeto não fornece um usuário padrão no `config/database.yml`. Antes de rodar o script de setup você deve definir as variáveis de ambiente do banco (veja a seção abaixo) ou criar explicitamente o usuário/owner desejado no PostgreSQL.

Se você prefere criar um usuário específico (por exemplo `arthur`) em vez de usar variáveis de ambiente, faça isso manualmente no Postgres. Porém a forma recomendada é definir as variáveis de ambiente para evitar dependências em um nome fixo.

3) Instalar rbenv + ruby-build e Ruby (3.4.7)

```bash
# rbenv
git clone https://github.com/rbenv/rbenv.git ~/.rbenv
cd ~/.rbenv && src/configure && make -C src
echo 'export PATH="$HOME/.rbenv/bin:$PATH"' >> ~/.bashrc
echo 'eval "$(rbenv init -)"' >> ~/.bashrc
export PATH="$HOME/.rbenv/bin:$PATH"
eval "$(rbenv init -)"

git clone https://github.com/rbenv/ruby-build.git ~/.rbenv/plugins/ruby-build

# Instalar Ruby 3.4.7 (conforme .ruby-version)
rbenv install 3.4.7
rbenv global 3.4.7

# checar
ruby -v
```

Observação sobre o Rails
--------------------------------
O Rails está declarado no `Gemfile`, portanto não é necessário instalá-lo globalmente: rodar `bundle install` no diretório do projeto instalará a gem `rails` e suas dependências.

Recomendações:
- Use `bin/rails` ou `bundle exec rails` para rodar comandos do Rails contra o conjunto de gems do projeto (recomendado).
- Se você preferir ter o executável `rails` disponível globalmente (não obrigatório), pode instalar com:

```bash
gem install rails
```

Instalar o `rails` globalmente pode ser útil para scaffolds rápidos, mas pode causar diferenças de versão se a versão do Rails global não coincidir com a versão listada no `Gemfile`.


4) Instalar bundler e gems do projeto

No diretório do projeto (recomendo clonar o repositório dentro do WSL, por exemplo em `~/projects/contratosjus`):

```bash
gem install bundler
cd ~/projects/contratosjus   # ou o caminho para o repo em /mnt/c/... se não clonou dentro do WSL
bundle config set path 'vendor/bundle'   # opcional, isola gems do projeto
bundle install
```

5) Configurar variáveis de ambiente (OBRIGATÓRIO antes de `bin/setup`)

Antes de rodar `bin/setup --skip-server` é necessário garantir que as variáveis de ambiente do banco estão corretas e que o usuário especificado pode conectar/criar bancos. Exemplos (bash):

```bash
export DATABASE_USERNAME=postgres   # usuário do Postgres que será usado pela aplicação
export DATABASE_PASSWORD=''         # se aplicável
export DATABASE_HOST=localhost
export DATABASE_PORT=5432
```

Para testar a conexão com o Postgres (útil para validar antes de rodar migrations):

```bash
# tenta conectar usando psql (substitua DATABASE_USERNAME/host/port conforme necessário)
psql -h "$DATABASE_HOST" -p "$DATABASE_PORT" -U "$DATABASE_USERNAME" -d postgres
```

Se o usuário não tiver os privilégios necessários para criar bancos ou rodar migrations, crie os bancos manualmente ou ajuste os privilégios. Exemplo para criar bancos com o superuser `postgres`:

```bash
sudo -u postgres createdb contratosjus_development || true
sudo -u postgres createdb contratosjus_test || true
```

6) Preparar o banco de dados e rodar setup

```bash
# prepara banco (migrations + seeds) sem iniciar o servidor
bin/setup --skip-server

# ou apenas
bin/rails db:prepare
```

7) Rodar servidor em modo desenvolvimento

```bash
bin/dev
# ou
bin/rails server
# A aplicação ficará acessível em http://localhost:3000

Alternativa: Docker

Se preferir usar Docker em vez de instalar Postgres localmente, você pode criar um container PostgreSQL e apontar `DATABASE_URL` para ele. Exemplo mínimo:

```bash
# rodar Postgres temporário
docker run --name contratosjus-postgres -e POSTGRES_PASSWORD=postgres -e POSTGRES_USER=postgres \
	-p 5432:5432 -d postgres:15

# export DATABASE_URL para o container
export DATABASE_URL=postgres://postgres:postgres@localhost:5432/contratosjus_development

# então rodar bundle, db:prepare e bin/dev localmente
```

Resolução de problemas comuns
- Erro `yaml.h not found` ou falha ao compilar `psych`: instale `libyaml-dev` (já incluído nos comandos acima). No Ubuntu: `sudo apt install libyaml-dev`.
- Erro ao compilar `pg` gem: falta `libpq-dev` ou `pg_config` não está no PATH. No Ubuntu: `sudo apt install libpq-dev postgresql`.
- `bundle install` travando/erro de permissão: rode `bundle config set path 'vendor/bundle'` e tente novamente. Se o erro persistir, cole a saída completa aqui.
- Se o projeto não iniciar e acusar problemas de versão do Ruby, verifique `.ruby-version` e reinstale a versão exata (3.4.7).

Notas finais
- Recomendo clonar o repositório dentro do WSL (ex.: `~/projects/contratosjus`) para melhor performance e menos problemas com permissões/arquivos quando comparado ao uso direto de `/mnt/c`.
- O script `bin/setup` automatiza as etapas de preparação do ambiente (gems + db). Use `--skip-server` se quiser evitar que ele inicie o servidor automaticamente.

Se algo falhar durante os passos acima, cole aqui a saída do erro (especialmente o trecho final do `bundle install` ou de `rbenv install`) e eu auxilio a corrigir especificamente.

