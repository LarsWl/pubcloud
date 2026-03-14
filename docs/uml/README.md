# UML Index

This directory contains UML diagrams generated from implemented code.

## Diagrams

- [mvp-domain-model.puml](./mvp-domain-model.puml) - current core model structure (`User`, `Invitation`, `AuditEvent`, `Folder`, `StoredFile`, `FileGrant`)
- [invite-acceptance-sequence.puml](./invite-acceptance-sequence.puml) - invitation acceptance request flow
- [file-download-upload-sequence.puml](./file-download-upload-sequence.puml) - download and upload request lifecycle through FilesController (auth, policy, Active Storage, redirect paths)
