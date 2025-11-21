# 🌍 Travel Planner App (Flutter)

Aplicativo mobile desenvolvido em **Flutter** para planejamento de viagens, aplicando conceitos de **Programação Orientada a Objetos (POO)** e arquitetura **MVVM**.

## 📱 Funcionalidades

- ✅ **Autenticação Simples**: Login com validação (e-mail e senha de 6+ caracteres)
- 📋 **Listagem de Viagens**: Visualização de todas as viagens cadastradas
- ➕ **CRUD Completo**: Adicionar, Editar e Excluir viagens
- 💾 **Persistência Local**: Banco de dados SQLite via `sqflite`
- 🧭 **Navegação**: Drawer lateral e rotas nomeadas
- 📅 **Seleção de Datas**: DatePicker nativo para datas de início e fim
- 💰 **Controle de Orçamento**: Campo para valor estimado da viagem
- 📝 **Notas**: Campo para observações e anotações sobre a viagem

## 🏗️ Arquitetura (MVVM)

O projeto segue o padrão **MVVM** (Model-View-ViewModel) com separação clara de responsabilidades:

```
📦 lib/
└── main.dart
    ├── 🗂️ MODEL (Camada de Domínio)
    │   └── Viagem - Classe que representa os dados da viagem
    │
    ├── 🗄️ INFRASTRUCTURE (Camada de Persistência)
    │   └── DatabaseHelper - Singleton para gerenciar SQLite
    │
    ├── 🎯 VIEWMODEL (Camada de Lógica)
    │   └── ViagemViewModel - Gerencia estado com ChangeNotifier
    │
    └── 🎨 VIEW (Camada de Interface)
        ├── LoginScreen - Tela de autenticação
        ├── HomeScreen - Lista de viagens
        └── ViagemFormScreen - Formulário de cadastro/edição
```

### 📚 Componentes da Arquitetura

- **Model (`Viagem`)**: Classe pura que representa os dados e regras de negócio básicas
- **Infrastructure (`DatabaseHelper`)**: Classe Singleton responsável pela conexão e comandos SQL diretos no banco de dados
- **ViewModel (`ViagemViewModel`)**: Gerencia o estado da aplicação usando `ChangeNotifier` e notifica a View quando os dados mudam
- **View (`Screens`)**: Telas do Flutter que apenas exibem dados e capturam interações do usuário, delegando a lógica para o ViewModel

## 🚀 Como Executar o Projeto

### ⚙️ Pré-requisitos

- [Flutter SDK](https://flutter.dev/docs/get-started/install) instalado (versão 3.0+)
- Editor de código (VS Code ou Android Studio)
- Um dos seguintes ambientes de execução:
  - Windows (para rodar como app desktop)
  - Navegador web (Chrome/Edge)
  - Emulador Android/iOS ou dispositivo físico

### 📋 Passo a Passo

1. **Clone ou baixe o projeto**:
   ```bash
   cd c:\Users\silva\Downloads\AV3\POO
   ```

2. **Instale as dependências**:
   ```bash
   flutter pub get
   ```

3. **Verifique os dispositivos disponíveis**:
   ```bash
   flutter devices
   ```

4. **Execute o projeto**:

   **Opção 1 - Windows Desktop (Recomendado):**
   ```bash
   flutter run -d windows
   ```

   **Opção 2 - Navegador Web:**
   ```bash
   flutter run -d edge
   # ou
   flutter run -d chrome
   ```

   **Opção 3 - Android (se o emulador estiver configurado):**
   ```bash
   flutter run -d emulator-5554
   ```

   **Opção 4 - Escolher dispositivo interativamente:**
   ```bash
   flutter run
   ```

### 🔥 Hot Reload

Durante o desenvolvimento, com o app rodando, você pode usar:
- **`r`** - Hot reload (recarrega as alterações instantaneamente)
- **`R`** - Hot restart (reinicia o app completamente)
- **`q`** - Quit (encerra o app)

## 📦 Dependências

```yaml
dependencies:
  provider: ^6.0.5          # Gerenciamento de estado
  sqflite: ^2.3.0           # Banco de dados SQLite
  path: ^1.8.3              # Manipulação de caminhos
  intl: ^0.18.1             # Formatação de datas
```

## 🎓 Conceitos de POO Aplicados

### 1. **Encapsulamento**
- Dados da classe `Viagem` são privados/finais
- Acesso ao banco de dados encapsulado no `DatabaseHelper`
- Controllers dos formulários são privados na classe State

### 2. **Herança**
- Widgets estendem `StatelessWidget` e `StatefulWidget`
- `ViagemViewModel` estende `ChangeNotifier`
- Uso de `State<T>` para gerenciar estado dos widgets

### 3. **Polimorfismo**
- Sobrescrita de métodos como `build()`, `dispose()` e `didChangeDependencies()`
- Implementação de métodos abstratos do Flutter

### 4. **Abstração**
- Separação clara entre camadas (Model, View, ViewModel)
- Interface de persistência isolada na camada Infrastructure
- ViewModel abstrai a complexidade do banco de dados para a View

### 5. **Padrão Singleton**
- `DatabaseHelper.instance` garante única instância do banco de dados

### 6. **Factory Pattern**
- `Viagem.fromMap()` - Factory constructor para criar objetos a partir de Map

## 💡 Como Usar o App

1. **Login**: 
   - E-mail: qualquer texto não vazio
   - Senha: mínimo 6 caracteres
   - Exemplo: `teste@email.com` / `123456`

2. **Adicionar Viagem**:
   - Clique no botão `+` (FloatingActionButton)
   - Preencha os campos (destino, datas, orçamento, notas)
   - Clique em "SALVAR VIAGEM"

3. **Editar Viagem**:
   - Clique nos 3 pontos da viagem desejada
   - Selecione "Editar"
   - Modifique os dados e salve

4. **Excluir Viagem**:
   - Clique nos 3 pontos da viagem desejada
   - Selecione "Excluir"
   - Confirme a exclusão

5. **Logout**:
   - Abra o menu lateral (ícone ☰)
   - Clique em "Sair"

## 🐛 Solução de Problemas

### Problema com Android/CMake
Se encontrar erro `CMake.exe` ao rodar no Android, use Windows ou Web:
```bash
flutter run -d windows
```

### Erro de dependências
```bash
flutter clean
flutter pub get
```

### Verificar instalação do Flutter
```bash
flutter doctor
```

## 📄 Licença

Este projeto foi desenvolvido para fins acadêmicos.

## 👨‍💻 Autor

Desenvolvido para a disciplina de **Desenvolvimento Mobile** - Programação Orientada a Objetos (POO)

---

**✨ Tecnologias:** Flutter | Dart | SQLite | Provider | MVVM