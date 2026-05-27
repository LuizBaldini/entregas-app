# 📦 Entregas App

Aplicativo Flutter para registro de entregas com armazenamento local e rastreamento GPS em tempo real. Desenvolvido para motoristas que trabalham em locais sem acesso à internet.

---

## ✨ Funcionalidades

- 📋 **Cadastro de entregas** com código, destinatário, endereço e status
- 📍 **Geolocalização automática** no momento do cadastro e edição
- 🗺️ **Mapa em tempo real** com rastreamento da posição atual
- 🚚 **Carrinho animado** que se move conforme o GPS atualiza
- 📏 **Linha tracejada** mostrando distância entre posição salva e posição atual
- 💾 **Banco de dados local** (SQLite) — funciona sem internet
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

---

## ⚙️ Pré-requisitos

Antes de rodar o projeto, certifique-se de ter instalado:

- [Flutter SDK](https://flutter.dev/docs/get-started/install) — versão **3.10.0** ou superior
- [Android Studio](https://developer.android.com/studio) com Android SDK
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

### 3. Configure as permissões (já incluídas no projeto)

**Android** — `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

### 4. Ative o Modo Desenvolvedor no Windows (se necessário)

```bash
start ms-settings:developers
```

### 5. Rode o app

**Em dispositivo físico (recomendado):**
```bash
# Ative a Depuração USB no celular, conecte o cabo e rode:
flutter devices         # veja o ID do dispositivo
flutter run -d <ID>
```

**Em emulador Android:**
```bash
# Abra um emulador no Android Studio, depois:
flutter run -d emulator-5554
```

---

## 📱 Configurar dispositivo Android físico

1. Vá em **Configurações → Sobre o telefone**
2. Toque **7 vezes** em **"Número da versão"**
3. Vá em **Configurações → Opções do desenvolvedor**
4. Ative **"Depuração USB"**
5. Conecte o cabo USB e aceite a permissão no celular

---

## 🗂️ Estrutura do projeto

```
lib/
├── main.dart                  # Entrada do app e configuração do tema
├── models/
│   └── entrega.dart           # Modelo de dados com toMap() e fromMap()
├── database/
│   └── db_helper.dart         # Configuração do SQLite e operações CRUD
└── screens/
    ├── listagem_screen.dart   # Tela principal com lista de entregas
    ├── cadastro_screen.dart   # Tela de cadastro com mapa em tempo real
    └── edicao_screen.dart     # Tela de edição com mapa e linha de distância
```

---

## 🗄️ Estrutura do banco de dados

**Tabela:** `entregas`

| Campo | Tipo | Descrição |
|-------|------|-----------|
| `id` | INTEGER (PK) | Identificador único |
| `codigo` | TEXT | Código da entrega |
| `destinatario` | TEXT | Nome do destinatário |
| `endereco` | TEXT | Endereço de entrega |
| `status` | TEXT | pendente / saiu para entrega / em transporte / entregue |
| `latitude` | REAL | Latitude no momento do registro |
| `longitude` | REAL | Longitude no momento do registro |
| `dataHora` | TEXT | Data e hora da última atualização |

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
- [CartoDB Basemaps](https://carto.com/basemaps/)