# ✈️ Travel Planner - Aplicativo de Reservas de Voos

> **Sistema inteligente de busca e reserva de passagens aéreas com voos gerados dinamicamente**

Aplicativo mobile desenvolvido em **Flutter** com arquitetura **MVVM**, utilizando **SQLite** e **sistema de dados mockados** para simular uma plataforma de reservas de voos estilo 123 Milhas / LATAM / Gol.

---

## 🎯 Características Principais

### 🎭 **Sistema Mockado Inteligente**
- ✅ **Banco de dados leve**: Apenas 200 cidades cadastradas (100 brasileiras + 100 internacionais)
- ✅ **Voos gerados em tempo real**: 10 opções criadas instantaneamente ao buscar
- ✅ **Horários aleatórios únicos**: Cada busca gera horários diferentes (05:00 - 22:45)
- ✅ **Preços dinâmicos**: Variação baseada em distância nacional/internacional
- ✅ **Login instantâneo**: Sem travamentos ou carregamentos demorados

### 📱 **Funcionalidades Completas**
- � **Sistema de Autenticação**: Login de usuários e administrador
- 🔍 **Busca Inteligente**: Pesquisa por cidade (nome ou código do aeroporto)
- ✈️ **Reserva de Voos**: Ida e volta com seleção de data
- � **Minhas Reservas**: Histórico completo de reservas do usuário
- 👨‍💼 **Painel Administrativo**: Dashboard com métricas e vendas totais
- 🎨 **UI Moderna**: Design inspirado em apps reais de companhias aéreas

---

## 🏗️ Arquitetura MVVM

```
📦 lib/
└── main.dart (1260+ linhas - Arquivo único para facilitar apresentação acadêmica)
    │
    ├── 🗂️ MODELS (Camada de Domínio)
    │   ├── User - Dados do usuário (com flag isAdmin)
    │   ├── Cidade - Cidades com aeroportos (nome, sigla, país)
    │   ├── Voo - Voo mockado com dados de origem/destino
    │   └── Reserva - Reserva completa (armazena dados dos voos)
    │
    ├── 🗄️ DATABASE (Camada de Persistência)
    │   └── DatabaseHelper
    │       ├── Singleton pattern
    │       ├── 3 tabelas: users, cidades, reservas
    │       ├── Seed de 200 cidades reais
    │       └── Geração de voos mockados sob demanda
    │
    ├── 🎯 VIEWMODEL (Camada de Lógica)
    │   └── AppViewModel (ChangeNotifier)
    │       ├── Gerenciamento de usuário logado
    │       ├── Busca de voos mockados
    │       ├── Criação de reservas
    │       └── Dados administrativos
    │
    └── 🎨 VIEWS (Camada de Interface)
        ├── LoginScreen - Autenticação com gradiente
        ├── RegisterScreen - Cadastro de novos usuários
        ├── UserHomeScreen - Busca de voos com tabs
        │   ├── Tab 1: Buscar Voos (com DatePicker)
        │   └── Tab 2: Minhas Reservas
        └── AdminDashboardScreen - Painel com métricas e vendas
```

---

## 🎭 Como Funciona o Sistema Mockado

### **Problema Resolvido:**
Ao invés de gerar **1,4 milhão de voos** no banco (causando travamento de vários minutos), o sistema:

1. **Armazena apenas cidades reais** no banco de dados
2. **Quando você busca** "São Paulo → Rio de Janeiro":
   - ✅ Valida se as cidades existem no banco
   - ✅ **Gera 10 voos fake instantaneamente** com:
     - Horários aleatórios únicos (ex: 06:15, 09:30, 14:00...)
     - Preços variados (R$ 500-3000 nacional, R$ 1500-4000 internacional)
     - Companhias aleatórias (Latam, Gol, Azul, Emirates, Air France...)
     - Classes: 80% Econômica, 20% Executiva (2.5x mais cara)
   - ✅ Ordena por horário e exibe

3. **Quando você confirma uma reserva**:
   - Salva os **dados completos do voo mockado** na tabela `reservas`
   - Na próxima busca, **novos voos aleatórios são gerados**
   - Suas reservas ficam salvas com os dados originais!

### **Resultado:**
- ⚡ **Performance**: Login em <2s (antes: congelava)
- 🎲 **Realismo**: Horários aleatórios dão impressão de banco real
- 💾 **Leveza**: Banco com ~2KB (antes: ~200MB)
- 🔄 **Flexibilidade**: Pode mudar preços/horários sem recriar banco

---

## 🗄️ Estrutura do Banco de Dados

### **Tabela `users`**
```sql
CREATE TABLE users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nome TEXT,
  email TEXT,
  senha TEXT,
  isAdmin INTEGER  -- 0 = usuário comum, 1 = administrador
)
```

### **Tabela `cidades`**
```sql
CREATE TABLE cidades (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nome TEXT,              -- Ex: "São Paulo", "Paris"
  siglaAeroporto TEXT,    -- Ex: "GRU", "CDG"
  pais TEXT               -- Ex: "Brasil", "França"
)
```
**Seed:** 200 cidades reais com códigos de aeroportos autênticos

### **Tabela `reservas`** (Denormalizada para armazenar voos mockados)
```sql
CREATE TABLE reservas (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  userId INTEGER,
  -- Dados do voo de IDA
  origemNome TEXT,
  destinoNome TEXT,
  dataIda TEXT,
  horarioIda TEXT,
  precoIda REAL,
  companhiaIda TEXT,
  -- Dados do voo de VOLTA (opcionais)
  dataVolta TEXT,
  horarioVolta TEXT,
  precoVolta REAL,
  companhiaVolta TEXT,
  -- Metadados
  dataReserva TEXT,
  status TEXT
)
```

---

## 🚀 Como Executar

### ⚙️ Pré-requisitos
- [Flutter SDK](https://flutter.dev/docs/get-started/install) 3.0+
- Android Studio / VS Code
- Emulador Android ou dispositivo físico

### 📋 Instalação

```bash
# 1. Clone o repositório
git clone https://github.com/Klayveer/Travel-Planner-App
cd Travel-Planner-App

# 2. Instale as dependências
flutter pub get

# 3. Execute o app
flutter run

# Ou escolha um dispositivo específico
flutter run -d <device-id>
```

### 🔑 Credenciais de Acesso

**Administrador:**
- Email: `admin@admin.com`
- Senha: `admin`

**Usuário Comum:**
- Crie sua conta na tela de registro

---

## 📦 Dependências

```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # Gerenciamento de Estado
  provider: ^6.0.5
  
  # Banco de Dados Local
  sqflite: ^2.3.0
  path: ^1.8.3
  
  # Formatação e Utilitários
  intl: ^0.18.1
```

---

## 💡 Como Usar o App

### 👤 **Fluxo do Usuário**

1. **Login / Registro**
   - Crie uma conta ou faça login
   - Usuários comuns vão para a tela de busca de voos

2. **Buscar Voos**
   - Digite cidade de origem (ex: "São Paulo" ou "GRU")
   - Digite cidade de destino (ex: "Rio" ou "GIG")
   - Selecione data de ida (e volta, se quiser)
   - Clique em "BUSCAR VOOS"

3. **Selecionar Voo**
   - Veja **10 opções de voos** gerados instantaneamente
   - Cada card mostra: horário, preço, companhia, classe
   - Clique em "SELECIONAR" no voo desejado
   - Se escolheu ida e volta, repita para o voo de retorno

4. **Confirmar Reserva**
   - Revise os dados (origem, destino, datas, preços)
   - Clique em "CONFIRMAR RESERVA"
   - Veja a confirmação com preço total

5. **Ver Minhas Reservas**
   - Tab "Minhas Reservas" mostra histórico completo
   - Cada reserva exibe: rota, data, horário, companhia, valor total

### 👨‍� **Fluxo do Administrador**

1. **Login como Admin**
   - Use credenciais: `admin@admin.com` / `admin`

2. **Dashboard Administrativo**
   - **Métricas em tempo real:**
     - 💰 Total de Vendas (R$)
     - 📊 Total de Reservas
     - 📈 Ticket Médio
   - **Lista de Vendas:**
     - Todas as reservas de todos os usuários
     - Nome do cliente, rota, data, valor

---

## 🎓 Conceitos de POO Aplicados

### 1. **Encapsulamento**
- Atributos `final` nas classes Model
- Métodos privados no DatabaseHelper
- Controllers privados nas telas

### 2. **Abstração**
- Separação MVVM (Model, View, ViewModel)
- Interface de persistência isolada
- ViewModel abstrai complexidade do banco

### 3. **Singleton Pattern**
```dart
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  // Garante única instância do banco de dados
}
```

### 4. **Factory Constructor**
```dart
factory Voo.fromMap(Map<String, dynamic> map) => Voo(...);
factory Reserva.fromMap(Map<String, dynamic> map) => Reserva(...);
```

### 5. **Observer Pattern**
```dart
class AppViewModel extends ChangeNotifier {
  void buscarVoos(...) {
    // Atualiza dados
    notifyListeners(); // Notifica a View
  }
}
```

### 6. **Dependency Injection**
```dart
Provider.of<AppViewModel>(context, listen: false)
// Injeção de dependência via Provider
```

---

## 🎨 Destaques da Interface

### 🎨 **Design System**
- **Cores:** Gradientes azul/roxo, cards com elevação
- **Tipografia:** Material Design 3
- **Ícones:** Material Icons + emojis para melhor UX
- **Componentes:** Cards, ListTiles, DatePicker nativo

### 📱 **Telas**

#### **LoginScreen**
- Gradiente linear (azul → roxo)
- Campos com validação em tempo real
- Botão para registrar novo usuário

#### **UserHomeScreen**
- TabBar com 2 abas (Buscar / Reservas)
- Campos de busca com autocomplete
- DatePicker para seleção de datas
- Lista de voos com cores por companhia

#### **AdminDashboardScreen**
- Cards com métricas principais
- Lista de vendas com avatar do usuário
- Indicadores visuais (ícones, cores)

---

## 🐛 Debugging e Logs

O app possui logs detalhados no console:

```dart
🔵 Iniciando reserva para userId: 1
🔵 Voo IDA: São Paulo → Rio de Janeiro
🔵 Salvando reserva no banco...
💾 Inserindo reserva no banco: {userId: 1, origemNome: São Paulo, ...}
✅ Reserva inserida com ID: 1
🔵 Recarregando dados do usuário...
✅ 1 reservas encontradas!
```

---

## 📊 Métricas do Projeto

- **Linhas de Código:** ~1260 linhas (arquivo único)
- **Classes:** 5 Models + 1 DatabaseHelper + 1 ViewModel + 4 Screens
- **Métodos:** ~40 funções
- **Banco de Dados:** 3 tabelas, 200 cidades seed
- **Performance:** Login <2s, busca de voos <100ms

---

## 🔮 Possíveis Melhorias Futuras

- [ ] Filtros avançados (preço, horário, companhia)
- [ ] Ordenação de voos (menor preço, melhor horário)
- [ ] Sistema de cancelamento de reservas
- [ ] Histórico de buscas
- [ ] Notificações push para promoções
- [ ] Integração com API real de voos
- [ ] Sistema de pagamento mockado
- [ ] QR Code para check-in

---

## � Licença

Este projeto foi desenvolvido para fins **acadêmicos** na disciplina de **Programação Orientada a Objetos**.

---

## 👨‍💻 Autor

**Desenvolvido para:** Disciplina de POO - Desenvolvimento Mobile  
**Tecnologias:** Flutter | Dart | SQLite | Provider | MVVM  
**Ano:** 2025

---

## 🆘 Troubleshooting

### ❌ "CMake.exe not found"
**Solução:** Execute no emulador Android ou dispositivo físico ao invés de Windows Desktop.

### ❌ Erro de compilação
```bash
flutter clean
flutter pub get
flutter run
```

### ❌ Banco de dados corrompido
O app usa `travel_pro_v6_mockado.db`. Se houver problemas, delete o banco:
```bash
# No Android (via adb shell)
adb shell
cd /data/data/com.example.poo/databases/
rm travel_pro_v6_mockado.db
```

### ❌ Voos não aparecem
- Verifique se digitou cidade válida (ex: "São Paulo", "Paris")
- Veja o console para mensagens de debug
- Certifique-se que selecionou uma data

---

**✨ Desenvolvido com Flutter e 💙**
