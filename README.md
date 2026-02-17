# 🚗 Sistema de Cadastro de Veículos - CRUD com Ruby on Rails

## �️ Banco de Dados: MongoDB Atlas

Este projeto utiliza **MongoDB Atlas** (banco de dados NoSQL na nuvem) ao invés de bancos relacionais tradicionais.

### **Configurando MongoDB Atlas**

1. **Criar conta gratuita:**
   - Acesse: https://www.mongodb.com/cloud/atlas/register
   - Crie uma conta gratuita

2. **Criar cluster:**
   - Clique em "Build a Database"
   - Escolha o plano **FREE** (M0)
   - Selecione a região mais próxima (ex: São Paulo, AWS)
   - Clique em "Create"

3. **Configurar acesso de rede:**
   - No menu lateral: **Network Access**
   - Clique em "Add IP Address"
   - Escolha "Allow Access from Anywhere" (0.0.0.0/0)
   - Confirme

4. **Criar usuário do banco:**
   - No menu lateral: **Database Access**
   - Clique em "Add New Database User"
   - Escolha "Password" como método de autenticação
   - Defina username e password (anote essas credenciais!)
   - Permissions: "Atlas Admin" (para desenvolvimento)
   - Clique em "Add User"

5. **Obter Connection String:**
   - Volte em **Database**
   - Clique em "Connect" no seu cluster
   - Escolha "Connect your application"
   - Copie a connection string (exemplo abaixo)

6. **Configurar variável de ambiente:**
   ```bash
   # Copie o arquivo .env.example
   cp .env.example .env
   
   # Edite o arquivo .env e substitua:
   # - username: seu usuário do MongoDB
   # - password: sua senha
   # - cluster0.xxxxx: seu cluster específico
   
   MONGODB_URI=mongodb+srv://username:password@cluster0.xxxxx.mongodb.net/simples_crud_development?retryWrites=true&w=majority
   ```

7. **Criar índices no banco:**
   ```bash
   bin/rails db:mongoid:create_indexes
   ```

---

## 📚 Aula: Entendendo a Comunicação entre os Arquivos

Este projeto é um CRUD completo de veículos construído com **Ruby on Rails 8.1**, **Hotwire**, **Tailwind CSS** e **MongoDB**. Vamos entender como todos os arquivos se comunicam para criar uma aplicação funcional.

---

## 🏗️ Arquitetura MVC (Model-View-Controller)

Rails segue o padrão **MVC**, que separa a aplicação em três camadas:

```
┌─────────────┐         ┌─────────────┐         ┌─────────────┐
│   BROWSER   │ ──────> │   ROUTES    │ ──────> │ CONTROLLER  │
└─────────────┘         └─────────────┘         └─────────────┘
                                                        │
                                                        ▼
                                                  ┌─────────────┐
                                                  │    MODEL    │
                                                  └─────────────┘
                                                        │
                                                        ▼
                                                  ┌─────────────┐
                                                  │  DATABASE   │
                                                  └─────────────┘
                                                        │
                                                        ▼
┌─────────────┐         ┌─────────────┐         ┌─────────────┐
│   BROWSER   │ <────── │    VIEW     │ <────── │ CONTROLLER  │
└─────────────┘         └─────────────┘         └─────────────┘
```

---

## 📂 Estrutura de Arquivos e Comunicação

### 1️⃣ **Rotas** (`config/routes.rb`)

É o **ponto de entrada** da aplicação. Define quais URLs correspondem a quais ações.

```ruby
Rails.application.routes.draw do
  resources :vehicles  # Cria automaticamente 7 rotas RESTful
  root "vehicles#index"
end
```

**O que `resources :vehicles` gera:**

| Método HTTP | URL                  | Action    | Descrição                |
|-------------|----------------------|-----------|--------------------------|
| GET         | `/vehicles`          | index     | Lista todos os veículos  |
| GET         | `/vehicles/new`      | new       | Formulário de novo       |
| POST        | `/vehicles`          | create    | Cria um veículo          |
| GET         | `/vehicles/:id`      | show      | Mostra um veículo        |
| GET         | `/vehicles/:id/edit` | edit      | Formulário de edição     |
| PATCH/PUT   | `/vehicles/:id`      | update    | Atualiza um veículo      |
| DELETE      | `/vehicles/:id`      | destroy   | Exclui um veículo        |

**Fluxo de comunicação:**
1. Usuário acessa `http://localhost:3000/vehicles`
2. Rails consulta `routes.rb` e identifica: `GET /vehicles → VehiclesController#index`
3. Rails chama o método `index` do `VehiclesController`

---

### 2️⃣ **Controller** (`app/controllers/vehicles_controller.rb`)

É o **maestro** da aplicação. Recebe as requisições, interage com o Model e escolhe qual View renderizar.

```ruby
class VehiclesController < ApplicationController
  before_action :set_vehicle, only: %i[show edit update destroy]

  # GET /vehicles
  def index
    @vehicles = Vehicle.all  # Busca TODOS os veículos do banco
  end

  # GET /vehicles/1
  def show
    # @vehicle já foi definido pelo before_action
  end

  # GET /vehicles/new
  def new
    @vehicle = Vehicle.new  # Cria um objeto vazio para o formulário
  end

  # POST /vehicles
  def create
    @vehicle = Vehicle.new(vehicle_params)

    if @vehicle.save  # Tenta salvar no banco
      redirect_to @vehicle, notice: "Veículo criado com sucesso."
    else
      render :new, status: :unprocessable_entity  # Mostra erros
    end
  end

  # PATCH/PUT /vehicles/1
  def update
    if @vehicle.update(vehicle_params)
      redirect_to @vehicle, notice: "Veículo atualizado com sucesso."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /vehicles/1
  def destroy
    @vehicle.destroy!
    redirect_to vehicles_path, notice: "Veículo excluído com sucesso."
  end

  private

  def set_vehicle
    @vehicle = Vehicle.find(params[:id])  # Busca o veículo pelo ID da URL
  end

  def vehicle_params
    # Strong Parameters: previne ataques de mass assignment
    params.require(:vehicle).permit(:marca, :modelo, :ano, :cor, :placa, :kilometragem)
  end
end
```

**Comunicação:**
- Controller ↔ Model: `Vehicle.all`, `@vehicle.save`, `@vehicle.update`
- Controller → View: Variáveis de instância (`@vehicles`, `@vehicle`)
- Controller → Browser: `redirect_to`, `render`

---

### 3️⃣ **Model** (`app/models/vehicle.rb`)

Representa os **dados** e a **lógica de negócio**. Com **Mongoid**, trabalha com documentos MongoDB ao invés de tabelas SQL.

```ruby
class Vehicle
  include Mongoid::Document      # Torna a classe um documento MongoDB
  include Mongoid::Timestamps    # Adiciona created_at e updated_at

  # Campos do documento (diferente do ActiveRecord, precisa declarar)
  field :marca, type: String
  field :modelo, type: String
  field :ano, type: Integer
  field :cor, type: String
  field :placa, type: String
  field :kilometragem, type: BigDecimal

  # Validações: garantem que os dados estejam corretos antes de salvar
  validates :marca, presence: { message: "deve ser preenchida" }
  validates :modelo, presence: { message: "deve ser preenchido" }
  validates :ano, presence: { message: "deve ser preenchido" }, 
                  numericality: { 
                    only_integer: true, 
                    greater_than: 1900, 
                    less_than_or_equal_to: -> { Time.current.year + 1 } 
                  }
  validates :cor, presence: { message: "deve ser preenchida" }
  validates :placa, presence: { message: "deve ser preenchida" }, 
                    uniqueness: { message: "já está cadastrada" },
                    format: { 
                      with: /\A[A-Z]{3}-?[0-9]{4}\z/, 
                      message: "deve estar no formato ABC-1234" 
                    }
  validates :kilometragem, presence: { message: "deve ser preenchida" }, 
                           numericality: { 
                             greater_than_or_equal_to: 0, 
                             message: "deve ser maior ou igual a zero" 
                           }

  # Callback: executa ANTES da validação
  before_validation :normalize_placa

  # Índices para melhor performance (MongoDB)
  index({ placa: 1 }, { unique: true })      # Índice único na placa
  index({ marca: 1, modelo: 1 })             # Índice composto

  private

  def normalize_placa
    # Remove caracteres especiais e converte para maiúscula
    self.placa = placa.upcase.gsub(/[^A-Z0-9]/, '') if placa.present?
  end
end
```

**O que o Model faz:**
- **Declaração de campos**: Define estrutura do documento (diferente de SQL que usa migrations)
- **Validações**: Impede que dados inválidos sejam salvos
- **Callbacks**: Executa código em momentos específicos (before_save, after_create, etc.)
- **Índices**: Melhora performance de buscas
- **Queries**: `Vehicle.all`, `Vehicle.find(id)`, `Vehicle.where(cor: "Preto")`
- **Persistência**: `save`, `update`, `destroy`

**Comunicação com MongoDB:**
```ruby
# Mongoid converte isso:
Vehicle.all

# Em query MongoDB:
db.vehicles.find()

# E retorna documentos como objetos Ruby:
[#<Vehicle _id: 507f1f77bcf86cd799439011, marca: "Toyota", modelo: "Corolla", ...>]

# Queries do Mongoid:
Vehicle.where(marca: "Toyota")          # db.vehicles.find({ marca: "Toyota" })
Vehicle.find("507f1f77bcf86cd799439011") # db.vehicles.findOne({ _id: ObjectId(...) })
Vehicle.where(ano: { "$gte": 2020 })    # db.vehicles.find({ ano: { $gte: 2020 } })
```

**Diferenças MongoDB vs SQL:**
- **ID**: `_id` (ObjectId) ao invés de `id` (integer)
- **Estrutura**: Documentos JSON ao invés de linhas em tabelas
- **Schema**: Flexível (sem migrations obrigatórias)
- **Relacionamentos**: Embedded documents ou referências

---

### 4️⃣ **Views** (`app/views/vehicles/`)

Apresenta os **dados** ao usuário. Usa **ERB** (Embedded Ruby) para misturar HTML com Ruby.

#### **index.html.erb** - Listagem

```erb
<% @vehicles.each do |vehicle| %>
  <div class="card">
    <h3><%= vehicle.marca %> <%= vehicle.modelo %></h3>
    <p>Placa: <%= vehicle.placa %></p>
    <%= link_to "Ver", vehicle %>
    <%= link_to "Editar", edit_vehicle_path(vehicle) %>
    <%= button_to "Excluir", vehicle, method: :delete %>
  </div>
<% end %>
```

**Comunicação:**
- Recebe `@vehicles` do Controller
- `link_to` e `button_to` geram URLs usando as rotas
- `vehicle` é convertido automaticamente para `/vehicles/:id`

#### **_form.html.erb** - Formulário Parcial

```erb
<%= form_with(model: vehicle) do |form| %>
  <%= form.text_field :marca %>
  <%= form.text_field :modelo %>
  <%= form.number_field :ano %>
  <%= form.submit "Salvar" %>
<% end %>
```

**Mágica do `form_with`:**
- Se `vehicle` é novo → `POST /vehicles` (action: create)
- Se `vehicle` já existe → `PATCH /vehicles/:id` (action: update)
- Envia dados como: `{ vehicle: { marca: "Toyota", modelo: "Corolla" } }`

---

### 5️⃣ **Migrations** (`db/migrate/`)

Define a **estrutura do banco de dados**.

```ruby
class CreateVehicles < ActiveRecord::Migration[8.1]
  def change
    create_table :vehicles do |t|
      t.string :marca
      t.string :modelo
      t.integer :ano
      t.string :cor
      t.string :placa
      t.decimal :kilometragem

      t.timestamps  # Cria created_at e updated_at
    end
  end
end
```

**Executar migration:**
```bash
bin/rails db:migrate
```

Isso cria a tabela `vehicles` no banco SQLite.

---

## ⚡ Hotwire: Atualizações sem JavaScript

**Hotwire** = **Turbo** (navegação rápida) + **Stimulus** (JavaScript mínimo)

### **Turbo Drive** - Navegação SPA

Quando você clica em um link:
1. Turbo intercepta o clique
2. Faz uma requisição AJAX
3. Substitui apenas o `<body>` da página
4. **Resultado**: Navegação instantânea sem recarregar CSS/JS

### **Turbo Frames** - Atualizações Parciais

```erb
<%= turbo_frame_tag dom_id(vehicle) do %>
  <div class="card">
    <%= render vehicle %>
  </div>
<% end %>
```

Quando você exclui um veículo:
1. Controller responde com `destroy`
2. Turbo **remove apenas o frame** daquele veículo
3. Página não recarrega!

### **Turbo Streams** - Atualizações em Tempo Real

```ruby
# Controller
def create
  @vehicle = Vehicle.new(vehicle_params)
  
  if @vehicle.save
    respond_to do |format|
      format.html { redirect_to @vehicle }
      format.turbo_stream  # Adiciona o card sem recarregar
    end
  end
end
```

---

## 🔄 Fluxo Completo: Criando um Veículo

### **Passo a passo:**

```
1. Usuário clica em "Novo Veículo"
   ↓
2. Browser: GET /vehicles/new
   ↓
3. Routes: vehicles#new
   ↓
4. Controller: 
   - Executa: @vehicle = Vehicle.new
   - Renderiza: app/views/vehicles/new.html.erb
   ↓
5. View new.html.erb:
   - Inclui: <%= render "form", vehicle: @vehicle %>
   - Formulário é exibido
   ↓
6. Usuário preenche e clica "Salvar"
   ↓
7. Browser: POST /vehicles com dados { vehicle: { marca: "Toyota", ... } }
   ↓
8. Routes: vehicles#create
   ↓
9. Controller#create:
   - Cria: @vehicle = Vehicle.new(vehicle_params)
   - Valida: @vehicle.save
   ↓
10. Model:
    - Executa: before_validation :normalize_placa
    - Valida: validates :marca, presence: true
    - Se válido: INSERT INTO vehicles ...
    - Se inválido: retorna erros
    ↓
11. Controller:
    - Se salvou: redirect_to @vehicle (show)
    - Se falhou: render :new (mostra erros)
    ↓
12. Browser exibe resultado
```

---

## 🎨 Tailwind CSS: Estilização

As classes do Tailwind são aplicadas diretamente nas Views:

```erb
<div class="bg-white rounded-lg shadow-sm border border-gray-200 p-6">
  <h1 class="text-3xl font-bold text-gray-900">Título</h1>
</div>
```

**Como funciona:**
1. Tailwind processa `app/assets/tailwind/application.css`
2. Escaneia todas as Views procurando classes
3. Gera apenas o CSS necessário em `app/assets/builds/application.css`
4. Layout inclui: `<%= stylesheet_link_tag :app %>`

---

## 🚀 Como Executar o Projeto

### **Pré-requisitos:**
- Ruby 3.2.0+
- Rails 8.1+
- rbenv (gerenciador de versões Ruby)
- Conta no MongoDB Atlas (gratuito)

### **Instalação:**

```bash
# 1. Clonar ou navegar até o projeto
cd simples_crud

# 2. Instalar dependências
bundle install

# 3. Configurar MongoDB Atlas (veja seção no topo)
cp .env.example .env
# Edite o .env com sua connection string do Atlas

# 4. Criar índices no MongoDB
bin/rails db:mongoid:create_indexes

# 5. Iniciar o servidor (Rails + Tailwind)
bin/dev

# 5. Acessar no navegador
http://localhost:3000
```

---

## 📖 Conceitos Importantes

### **Strong Parameters**
Previne que usuários maliciosos enviem dados não autorizados:

```ruby
def vehicle_params
  params.require(:vehicle).permit(:marca, :modelo, :ano, :cor, :placa, :kilometragem)
end
```

### **RESTful Routes**
URLs seguem um padrão previsível:
- **GET** para buscar dados
- **POST** para criar
- **PATCH/PUT** para atualizar
- **DELETE** para excluir

### **Convenção sobre Configuração**
Rails adivinha automaticamente:
- `VehiclesController` → busca views em `app/views/vehicles/`
- `Vehicle` model → usa tabela `vehicles`
- `Vehicle.find(1)` → `SELECT * FROM vehicles WHERE id = 1`

### **DRY (Don't Repeat Yourself)**
- Partials (`_form.html.erb`) reutilizam código
- `before_action` evita repetição no Controller
- Helpers centralizam lógica de apresentação

---

## 🔍 Debugging e Ferramentas

### **Console do Rails:**
```bash
bin/rails console

# Testar queries:
Vehicle.all
Vehicle.create(marca: "Honda", modelo: "Civic", ano: 2024, cor: "Prata", placa: "ABC1234", kilometragem: 0)
Vehicle.find(1)
```

### **Ver Rotas:**
```bash
bin/rails routes | grep vehicles
```

### **Logs:**
Abra `log/development.log` para ver queries SQL e erros.

---

## 📚 Recursos para Aprender Mais

- [Rails Guides](https://guides.rubyonrails.org/) - Documentação oficial
- [Hotwire Handbook](https://hotwired.dev/) - Turbo e Stimulus
- [Tailwind CSS Docs](https://tailwindcss.com/docs) - Classes CSS
- [Ruby Style Guide](https://rubystyle.guide/) - Boas práticas

---

## 🎯 Desafios para Praticar

1. **Adicionar fotos** aos veículos (Active Storage)
2. **Criar categorias** (SUV, Sedan, etc.) com relacionamento
3. **Implementar busca** por marca/modelo
4. **Adicionar paginação** (gem Kaminari)
5. **Criar sistema de login** (gem Devise)
6. **Exportar para PDF** (gem Prawn)

---

**Desenvolvido como projeto de estudos de Ruby on Rails 🚀**
