# AXTRACK Telegram MCP integration

This repository is a fork of `leshchenko1979/fast-mcp-telegram`; upstream Git history remains authoritative for the imported core. The Synology deployment currently remains owned by `AXTRACK/agent-gateway`.

## Source and deployment boundaries

- This fork owns future AXTRACK Telegram user-account MCP extensions and regression tests.
- `AXTRACK/app-agent-notifications` owns fixed-destination Bot API notification and emergency behavior. Do not merge that runtime into this MTProto fork.
- `AXTRACK/agent-gateway` owns Compose, runtime volumes, session persistence, tunnel endpoints, credentials, image pinning, backup and rollback.

## Read-state extension acceptance contract (not yet implemented)

1. `list_dialogs` enumerates the authenticated user's dialogs with bounded pagination and applies the existing principal/session ACL **before returning any peer or metadata**.
2. `get_read_state(chat_id)` returns Telegram read state only after the same ACL check. It must never acknowledge or advance the read cursor.
3. `mark_chat_read(chat_id, max_id)` is a separately permissioned **write** capability, disabled for read-only profiles. It checks chat ACL, validates the bounded target message ID, records an audit event and advances the cursor only after an explicit tool call. No read or digest operation invokes it implicitly.
4. Raw MTProto remains disabled in normal ChatGPT profiles; no generic write permissions are granted by these helpers.
5. Regression coverage must include forbidden chats, bot sessions, pagination boundaries, read-only profiles, absent/invalid message IDs, and verification that read calls do not change unread state.

## Migration gates

No new read-state tool is claimed as available by this document. Before release: implement against current upstream registration/auth/ACL abstractions, validate deterministic tests through `AXTRACK/build-tests` at the exact candidate SHA, perform selected live Telegram account acceptance checks, then publish an immutable image and switch `AXTRACK/agent-gateway` by explicit image pin with rollback.

## Repository maintenance

Authorized AXTRACK maintainers follow the current [unified repository maintenance contract](https://github.com/AXTRACK/Codex/blob/main/ChatGPT/ProjectReferences/_SYSTEM_GITHUB_WORKFLOW.md#unified-repository-maintenance) (internal access required). Use the actual default branch, master, subject to protection. Reconcile confirmed fork documentation and relevant issues; upstream synchronization, ACL changes, sending messages, cursor advancement, release and deployment retain their separate gates. The deployment owner remains agent-gateway. Preserve branch protection and required checks.

### Inherited workflow triggers

The upstream `deploy.yml` and `deploy-collector.yml` definitions declare path-filtered `push` triggers on `master` and manual dispatch. The upstream `publish.yml` definition triggers on release publication. The presence of these files is not evidence that they are configured for AXTRACK production. Before integrating a change that matches a deployment path, or publishing a release, confirm the applicable workflow and environment state with the deployment owner; merge approval alone is not deployment approval. Do not dispatch these upstream workflows or supply deployment credentials as routine maintenance. AXTRACK Synology rollout remains an explicit image-pin change in `AXTRACK/agent-gateway` with validation and rollback.
