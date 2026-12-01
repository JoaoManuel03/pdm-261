# Consulta de CEP em Flutter

Aplicativo Flutter que consulta endereços pelo CEP usando a API pública [ViaCEP](https://viacep.com.br). Cada consulta bem-sucedida entra em uma lista na tela, que pode ser atualizada com pull-to-refresh.

Este projeto foi desenvolvido como exemplo de integração entre um app Flutter e uma API REST, cobrindo requisição HTTP, tratamento de erros, decodificação de JSON, gerenciamento de estado e construção de listas dinâmicas.

## Funcionalidades

- Consulta de endereço a partir de um CEP digitado (com ou sem hífen)
- Validação do formato antes de enviar a requisição
- Indicador de progresso durante a busca
- Mensagens amigáveis para CEP inexistente, falta de internet, timeout e resposta inválida
- Lista dinâmica com `ListView.builder`, mostrando logradouro, bairro, cidade, UF e CEP
- Remoção individual de itens da lista
- Pull-to-refresh para consultar novamente todos os CEPs da lista



## Tecnologias

- [Flutter](https://flutter.dev) (Material 3)
- [Dart](https://dart.dev)
- Pacote [`http`](https://pub.dev/packages/http) para requisições HTTP
- API [ViaCEP](https://viacep.com.br), gratuita e sem necessidade de chave

## Pré-requisitos

- Flutter SDK 3.x ou superior (`flutter --version` para verificar)
- Android Studio, Xcode ou um navegador, conforme a plataforma de execução
- Conexão com a internet

## Como executar

```bash
# 1. Clone o repositório
git clone https://github.com/SEU_USUARIO/consulta_cep.git
cd consulta_cep

# 2. Instale as dependências
flutter pub get

# 3. Execute o aplicativo
flutter run
```

Para gerar o APK de release no Android:

```bash
flutter build apk --release
```

## Permissão de internet (Android)

Em `android/app/src/main/AndroidManifest.xml`, dentro de `<manifest>`, deve existir:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

Sem essa permissão, as requisições falham em builds de release.

## Estrutura do projeto

```
lib/
├── main.dart                  # Ponto de entrada e tema
├── models/
│   └── cep.dart               # Modelo Cep com fromJson
├── services/
│   └── cep_service.dart       # Requisição HTTP, timeout e tratamento de erros
└── screens/
    └── home_page.dart         # Tela com campo de busca, lista e pull-to-refresh
```

## Como funciona

1. O usuário digita um CEP e toca em **Buscar**.
2. `CepService` remove caracteres não numéricos e confere se há 8 dígitos.
3. Uma requisição GET é enviada para `https://viacep.com.br/ws/{cep}/json/`, com timeout de 10 segundos.
4. A resposta é decodificada e convertida em um objeto `Cep`.
5. A tela é atualizada com `setState`, e o novo item aparece no topo da lista.

## Tratamento de erros

| Situação | Mensagem exibida |
|---|---|
| CEP com menos ou mais de 8 dígitos | O CEP deve ter 8 dígitos. |
| CEP não existente (`"erro": true` na API) | CEP não encontrado. |
| Sem conexão com a internet | Sem conexão com a internet. |
| Timeout após 10 segundos | A conexão demorou demais. Tente novamente. |
| Servidor fora do ar ou status diferente de 200 | Serviço indisponível no momento (código ...). |
| Resposta que não é JSON válido | O servidor enviou uma resposta inválida. |

## Limitações conhecidas

- A lista não é persistida. Ao fechar o app, os resultados são perdidos.
- A função de pull-to-refresh consulta novamente todos os CEPs de uma vez. Com listas muito grandes, isso pode ser lento. Uma alternativa seria limitar o número de requisições simultâneas.
- A versão web não usa `dart:io`, então o tratamento de `SocketException` precisa de ajuste para essa plataforma.

## Possíveis evoluções

- Persistir a lista com `shared_preferences` ou `sqflite`
- Migrar o estado para `Provider`, `Cubit` (flutter_bloc) ou Riverpod
- Executar o `jsonDecode` em um isolate com `compute()` para listas grandes
- Adicionar testes unitários para `CepService` com um cliente HTTP simulado (`MockClient`, do pacote `http/testing.dart`)

## Variações do projeto

A mesma estrutura serve para outras APIs REST, mudando apenas o serviço e o modelo:

- **Países:** [REST Countries](https://restcountries.com)
- **Pokémon:** [PokeAPI](https://pokeapi.co)
- **Livros:** [Open Library](https://openlibrary.org/developers/api)
- **Filmes:** [TMDB](https://developer.themoviedb.org) (exige chave de API)

## Autor

Nome: SEU_NOME
Curso / Disciplina: NOME_DA_DISCIPLINA

## Licença

Projeto de uso acadêmico. Adicione uma licença (por exemplo, MIT) se quiser permitir reuso.