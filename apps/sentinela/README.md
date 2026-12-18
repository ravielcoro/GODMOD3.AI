# Sentinela

App de segurança no mesmo gênero de apps de ocorrência/pânico: login, abrir
ocorrência com foto e localização, acompanhar status. Escrito do zero, código
e nome próprios — não é cópia de nenhum app de terceiro.

Nome "Sentinela" e pacote `com.sentinela.app` são ponto de partida; troque
pelo seu próprio nome e domínio antes de publicar.

## O que tem

- Login por e-mail/senha (Firebase Auth).
- Lista de ocorrências em tempo real (Firestore), por status: aberta,
  atendida, fechada.
- Nova ocorrência: descrição, foto (câmera ou galeria), localização GPS no
  momento do envio.
- Notificação local na hora que a ocorrência é criada.
- Funções puras de validação e formatação em `lib/models/ocorrencia.dart`,
  testadas em `test/ocorrencia_test.dart` sem precisar do Firebase.

## O que NÃO tem (gated, falta entrada sua)

- **Notificação push pra outro usuário** (ex: avisar o porteiro quando um
  morador abre ocorrência). Isso precisa de uma Cloud Function do Firebase
  que eu não escrevi aqui, porque precisa rodar no seu projeto Firebase
  publicado por você. Fica como próximo passo.
- **Papéis de usuário** (morador vs. segurança vs. admin). Hoje todo usuário
  logado vê e cria ocorrência igual. Dá pra adicionar com um campo `papel`
  no Firestore e regra de segurança correspondente.

## Configurar o Firebase (obrigatório antes de rodar)

1. Crie um projeto em https://console.firebase.google.com.
2. Ative **Authentication → E-mail/senha**.
3. Ative **Firestore Database** (modo produção) e **Storage**.
4. No console, em **Configurações do projeto → Seus apps**, adicione um app
   Android com o pacote `com.sentinela.app` (ou o que você trocar no
   `applicationId`). O console mostra 5 valores: `apiKey`, `appId`,
   `messagingSenderId`, `projectId`, `storageBucket`. Esses valores são
   públicos de propósito (identificam o app, não dão acesso sozinhos — quem
   protege de verdade são as regras do Firestore/Storage do passo 5), então
   dá pra colar eles aqui no chat que eu preencho o `lib/firebase_options.dart`
   direto, sem precisar instalar a CLI do Firebase em lugar nenhum.
   Se preferir fazer sozinho, a alternativa oficial é:
   ```
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   O arquivo `lib/firebase_options.dart` deste pacote está com valores
   `UNSET` — o app compila, mas trava ao abrir até esses 5 valores virarem
   reais, de um jeito ou de outro.
5. Regras do Firestore sugeridas (ajuste depois):
   ```
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /ocorrencias/{id} {
         allow read: if request.auth != null;
         allow create: if request.auth != null
           && request.resource.data.autorId == request.auth.uid;
         allow update, delete: if false;
       }
     }
   }
   ```

## Build

Não compilado aqui — este ambiente não tem o Flutter SDK instalado.

```
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

O APK fica em `build/app/outputs/flutter-apk/app-release.apk`. Para instalar
no celular: copie o APK, abra com um gerenciador de arquivos e confirme a
instalação de fonte desconhecida.

Também incluí `.github/workflows/build-apk.yml`: se você subir este projeto
pro GitHub, ele builda o APK automaticamente e disponibiliza como artifact
do Actions, sem precisar instalar nada no seu notebook.

## Verificar antes de usar

- [ ] `flutter pub get` sem erro.
- [ ] `flutter test` passando (valida as funções puras).
- [ ] `firebase_options.dart` preenchido com os 5 valores do SEU projeto
      Firebase (via chat ou via `flutterfire configure`), sem nenhum `UNSET`
      sobrando.
- [ ] Login de teste criado no Firebase Console (Authentication → Users).
- [ ] Testar no celular: criar ocorrência, conferir se aparece no Firestore
      Console com foto no Storage e coordenadas plausíveis.
