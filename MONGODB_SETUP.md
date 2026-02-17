# 🗄️ Guia Rápido: Configuração MongoDB Atlas

## ✅ Checklist de Configuração

### 1. Criar Conta e Cluster (5 minutos)

1. **Acesse:** https://www.mongodb.com/cloud/atlas/register
2. **Crie uma conta** gratuita com email/Google/GitHub
3. **Crie um projeto** (ex: "Rails CRUD")
4. **Crie um cluster:**
   - Clique em "Build a Database"
   - Selecione: **FREE** (M0 - 512MB)
   - Provider: AWS ou Google Cloud
   - Região: São Paulo (sa-east-1) ou mais próxima
   - Clique em "Create"
   - Aguarde 1-3 minutos até o cluster estar pronto ✅

---

### 2. Configurar Segurança

#### **A. Network Access (Permitir conexões)**

1. Menu lateral: **Network Access**
2. Clique em "Add IP Address"
3. Escolha uma opção:
   - **Desenvolvimento:** "Allow Access from Anywhere" (0.0.0.0/0)
   - **Produção:** Adicione apenas IPs específicos
4. Clique em "Confirm"

#### **B. Database Access (Criar usuário)**

1. Menu lateral: **Database Access**
2. Clique em "Add New Database User"
3. Preencha:
   - **Username:** Ex: `railsuser`
   - **Password:** Clique em "Autogenerate" ou crie uma senha forte
   - **⚠️ ANOTE essas credenciais!**
4. Database User Privileges: `Atlas Admin` (desenvolvimento)
5. Clique em "Add User"

---

### 3. Obter Connection String

1. Menu: **Database**
2. No seu cluster, clique em "Connect"
3. Escolha: **"Connect your application"**
4. Driver: Ruby / Version: 2.6 or later
5. Copie a connection string:

```
mongodb+srv://railsuser:<password>@cluster0.xxxxx.mongodb.net/?retryWrites=true&w=majority
```

**⚠️ IMPORTANTE:** Substitua `<password>` pela senha real do usuário!

---

### 4. Configurar Projeto Rails

```bash
# 1. Navegue até o projeto
cd simples_crud

# 2. Copie o arquivo de exemplo
cp .env.example .env

# 3. Edite o .env
nano .env
# ou
code .env
```

**Cole sua connection string no .env:**

```env
MONGODB_URI=mongodb+srv://railsuser:SUA_SENHA_AQUI@cluster0.xxxxx.mongodb.net/simples_crud_development?retryWrites=true&w=majority
```

**Dicas:**
- Substitua `SUA_SENHA_AQUI` pela senha do usuário
- Adicione `/simples_crud_development` antes do `?` para especificar o banco
- Mantenha `retryWrites=true&w=majority`

---

### 5. Testar Conexão

```bash
# Criar índices (primeira vez)
bin/rails db:mongoid:create_indexes

# Testar no console
bin/rails console

# No console, teste:
Vehicle.count
# Deve retornar: 0

Vehicle.create(marca: "Tesla", modelo: "Model 3", ano: 2024, cor: "Branco", placa: "ABC1234", kilometragem: 0)
# Deve criar com sucesso ✅

Vehicle.all
# Deve listar o veículo criado

exit
```

---

### 6. Iniciar o Servidor

```bash
bin/dev
```

Acesse: http://localhost:3000

---

## 🔍 Visualizar Dados no Atlas

1. No MongoDB Atlas, vá em **Database**
2. Clique em "Browse Collections" no seu cluster
3. Navegue: `simples_crud_development` → `vehicles`
4. Você verá os documentos criados!

---

## 🐛 Problemas Comuns

### ❌ Erro: "Authentication failed"

**Causa:** Senha incorreta no .env

**Solução:**
1. Copie a senha novamente do MongoDB Atlas
2. Se necessário, resete a senha em Database Access
3. Atualize o .env

### ❌ Erro: "Connection timeout"

**Causa:** IP não está na whitelist

**Solução:**
1. Vá em Network Access no Atlas
2. Adicione 0.0.0.0/0 (Allow from anywhere)

### ❌ Erro: "No client configuration found"

**Causa:** Variável de ambiente não carregada

**Solução:**
```bash
# Verifique se o .env existe
cat .env

# Reinicie o servidor
Ctrl+C
bin/dev
```

---

## 📊 Comandos Úteis do Mongoid

```bash
# Console Rails
bin/rails console

# Listar todos
Vehicle.all

# Buscar por campo
Vehicle.where(marca: "Toyota")

# Buscar um específico
Vehicle.find("507f1f77bcf86cd799439011")

# Contar documentos
Vehicle.count

# Criar
Vehicle.create!(marca: "Honda", modelo: "Civic", ano: 2023, cor: "Prata", placa: "XYZ5678", kilometragem: 15000)

# Atualizar
vehicle = Vehicle.first
vehicle.update(kilometragem: 20000)

# Deletar
vehicle.destroy

# Busca avançada
Vehicle.where(ano: { "$gte": 2020 })  # ano >= 2020
Vehicle.where(marca: /^T/i)           # marca começa com T (case insensitive)

# Criar índices
Vehicle.create_indexes
```

---

## 🔒 Segurança em Produção

**⚠️ NUNCA comite o arquivo .env no Git!**

Já está configurado no `.gitignore`:
```
/.env*
```

**Para produção (Heroku, etc):**
```bash
# Configure como variável de ambiente do sistema
heroku config:set MONGODB_URI="mongodb+srv://..."
```

---

## 💡 Vantagens do MongoDB

✅ **Schema flexível:** Adicione campos sem migrations  
✅ **Escalabilidade horizontal:** Fácil sharding  
✅ **JSON nativo:** Perfeito para APIs REST  
✅ **Atlas gratuito:** 512MB sem custo  
✅ **Queries poderosas:** Agregações e índices  

---

**Pronto! Seu CRUD Rails está rodando com MongoDB Atlas! 🚀**
