const identity = @import("identity/identity.zig");
const crypto = @import("crypto/crypto.zig");
const storage = @import("storage/storage.zig");
const transport = @import("transport/transport.zig");
const server = @import("server/server.zig");
const voice = @import("voice/voice.zig");
const client_interface = @import("client/interface.zig");

pub export fn cd_module_init() callconv(.c) c_int {
    identity.cd_identity_initialize();
    crypto.cd_crypto_initialize();
    storage.CD_storage_initialize(.client_long_term) catch return 1;
    transport.cd_transport_initialize();
    server.cd_server_initialize();
    voice.cd_voice_initialize();
    client_interface.cd_interface_initialize();
    return 0;
}
