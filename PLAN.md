# CommuniDirect Refactor Plan

- Overlly sociallized setup
- No long text support besides email
- No long term storage
- No decentralized option
- Unique id per platform
- No voice support for some

**Overall: Not one platform can have all requirements and maintain only as communication without social.**

## Advantages of CommuniDirect

- Long text and short text support
- Instant response
- Privacy end2end encrypt
- Long term storage
- File attachment
- Easy ui & multiple device
- Optional centralized servers
- Contacts
- Unified recipient id
- Allow non-friend people to send
- Global posts & subscription recieve
- Group chats
- Voice streaming
- Different profiles for different people

**Everything combined in one, with privacy**

## Supported transport methods

- Private centralized server to store only the messages, recipient connects to own server and fetch message, sender place message on recipient server.
- P2P single message and WireGuard stream / group messages.
- P2P and P2Server fountain transfer protocol.

## Encryption methods

- ChaCha20-Poly1305 with single use password
- MLDSA44-ED25519 long term encryption
