# 📦 Entregas App

Aplicativo Flutter para registro de entregas com armazenamento local e rastreamento GPS em tempo real. Desenvolvido para motoristas que trabalham em locais sem acesso à internet, com sincronização automática com Firebase quando a conexão estiver disponível.

---

## ✨ Funcionalidades

- 📋 **Cadastro de entregas** com código, destinatário, endereço e status
- 📍 **Geolocalização automática** no momento do cadastro e edição
- 🗺️ **Mapa em tempo real** com rastreamento da posição atual
- 🚚 **Carrinho animado** que se move conforme o GPS atualiza
- 📏 **Linha tracejada** mostrando distância entre posição salva e posição atual
- 💾 **Banco de dados local** (SQLite) — funciona sem internet
- ☁️ **Sincronização automática** com Firebase Realtime Database
- 🔄 **Modo offline** — salva localmente e sincroniza quando conectar
- ✏️ **Editar** entregas já cadastradas
- 🗑️ **Excluir** com swipe + confirmação
- 🎨 **Interface moderna** com cores por status

---

## 🛠️ Tecnologias

| Pacote | Versão | Uso |
|--------|--------|-----|
| `sqflite` | ^2.3.0 | Banco de dados local SQLite |
| `path` | ^1.9.0 | Caminhos de arquivo |
| `geolocator` | ^13.0.0 | GPS e localização |
| `flutter_map` | ^7.0.2 | Mapa interativo |
| `latlong2` | ^0.9.1 | Coordenadas geográficas |
| `intl` | ^0.19.0 | Formatação de data/hora |
| `firebase_core` | ^3.0.0 | Inicialização do Firebase |
| `firebase_database` | ^11.0.0 | Realtime Database |
| `connectivity_plus` | ^6.0.0 | Verificação de conexão |

---

## ⚙️ Pré-requisitos

Antes de rodar o projeto, certifique-se de ter instalado:

- [Flutter SDK](https://flutter.dev/docs/get-started/install) — versão **3.10.0** ou superior
- [Android Studio](https://developer.android.com/studio) com Android SDK
- [Node.js](https://nodejs.org/en) — para o Firebase CLI
- [Git](https://git-scm.com/)

Verifique sua instalação:
```bash
flutter doctor
```

---

## 🚀 Como rodar o projeto

### 1. Clone o repositório

```bash
git clone https://github.com/seu-usuario/entregas-app.git
cd entregas-app
```

### 2. Instale as dependências

```bash
flutter pub get
```

### 3. Configure o Firebase

O projeto já vem com o `firebase_options.dart` configurado. Se precisar reconfigurar:

```bash
# Instale o Firebase CLI
npm install -g firebase-tools
firebase login

# Instale o FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure o projeto
flutterfire configure
```

### 4. Ative o Modo Desenvolvedor no Windows (se necessário)

```bash
start ms-settings:developers
```

### 5. Rode o app

**Em dispositivo físico (recomendado):**
```bash
flutter devices         # veja o ID do dispositivo
flutter run -d <ID>
```

**Em emulador Android:**
```bash
flutter run -d emulator-5554
```

---

## 📱 Configurar dispositivo Android físico

1. Vá em **Configurações → Sobre o telefone**
2. Toque **7 vezes** em **"Número da versão"**
3. Vá em **Configurações → Opções do desenvolvedor**
4. Ative **"Depuração USB"**
5. Conecte o cabo USB e aceite a permissão no celular
6. Selecione **"Transferência de arquivos"** quando aparecer a notificação USB

---

## 🗂️ Estrutura do projeto

```
lib/
├── main.dart                  # Entrada do app, inicialização do Firebase e tema
├── firebase_options.dart      # Configurações do Firebase (gerado pelo FlutterFire CLI)
├── models/
│   └── entrega.dart           # Modelo de dados com toMap(), toFirebaseMap() e fromMap()
├── database/
│   ├── db_helper.dart         # SQLite + lógica de sincronização com Firebase
│   └── firebase_helper.dart   # Operações diretas no Realtime Database
└── screens/
    ├── listagem_screen.dart   # Tela principal com lista de entregas
    ├── cadastro_screen.dart   # Tela de cadastro com mapa em tempo real
    └── edicao_screen.dart     # Tela de edição com mapa e linha de distância
```

---

## 🗄️ Estrutura do banco de dados SQLite

**Tabela:** `entregas`

| Campo | Tipo | Descrição |
|-------|------|-----------|
| `id` | INTEGER (PK) | Identificador único local |
| `codigo` | TEXT | Código da entrega |
| `destinatario` | TEXT | Nome do destinatário |
| `endereco` | TEXT | Endereço de entrega |
| `status` | TEXT | pendente / saiu para entrega / em transporte / entregue |
| `latitude` | REAL | Latitude no momento do registro |
| `longitude` | REAL | Longitude no momento do registro |
| `dataHora` | TEXT | Data e hora da última atualização |
| `firebaseKey` | TEXT | Chave do registro no Realtime Database |
| `sincronizado` | INTEGER | 0 = pendente, 1 = sincronizado |

---

## 🔄 Fluxo de sincronização

```
Usuário faz qualquer ação (inserir/editar/excluir)
        ↓
1. Salva no SQLite IMEDIATAMENTE
   → app responde na hora, sem travar
        ↓
2. Em segundo plano → sincroniza com Firebase
   ├── COM internet:
   │   ├── Novo registro    → cria no Firebase com nova chave
   │   ├── Registro editado → atualiza só esse registro no Firebase
   │   └── Registro excluído → remove do Firebase
   └── SEM internet:
       → fica com sincronizado = 0
       → quando abrir a lista com internet, sincroniza automaticamente
```

---

## 🗺️ Sobre o mapa

O app usa **CartoDB** como provedor de tiles — gratuito, sem necessidade de API key e sem restrições de uso.

**Legenda do mapa:**
- 📍 Marcador azul fixo = posição salva no banco
- 🚚 Carrinho verde = você está na mesma posição
- 🚚 Carrinho laranja = você está em posição diferente
- Linha tracejada azul = trajeto entre posição salva e posição atual

---

## 📋 Como usar o app

1. Abra o app — a tela inicial mostra todas as entregas cadastradas
2. Toque em **"+ Nova Entrega"** para cadastrar
3. O mapa abre automaticamente com sua posição em tempo real
4. Preencha os campos e toque em **"Salvar com Localização"**
5. Para **editar**, toque em qualquer entrega da lista
6. Para **excluir**, deslize o card para a esquerda e confirme

---

## 🐛 Problemas comuns

**`symlink support` error no Windows:**
```bash
start ms-settings:developers
# Ative o Modo Desenvolvedor e reinicie o terminal
```

**GPS não funciona no emulador:**
> Use um dispositivo físico para testar a geolocalização corretamente.

**Mapa não carrega (403):**
> Verifique a conexão com a internet. O mapa requer internet para carregar os tiles pela primeira vez.

**`adb` não reconhecido:**
```bash
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" devices
```

**Celular não aparece nos dispositivos:**
> Desconecte e reconecte o cabo USB, selecione "Transferência de arquivos" e aceite o popup de depuração USB no celular.

---

## 👀 Visualizar o banco de dados

```bash
# Copiar banco para o cartão SD do celular:
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" shell "run-as com.example.app cp /data/data/com.example.app/databases/entregas.db /sdcard/entregas.db"

# Baixar para o PC:
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" pull /sdcard/entregas.db "$env:USERPROFILE\Desktop\entregas.db"
```

Abra o arquivo com o [DB Browser for SQLite](https://sqlitebrowser.org/dl/).

---

## 📚 Referências

- [Flutter Documentation](https://flutter.dev/docs)
- [sqflite — Persist data with SQLite](https://docs.flutter.dev/cookbook/persistence/sqlite)
- [geolocator package](https://pub.dev/packages/geolocator)
- [flutter_map package](https://pub.dev/packages/flutter_map)
- [Firebase Realtime Database](https://firebase.google.com/docs/database)
- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [CartoDB Basemaps](https://carto.com/basemaps/)