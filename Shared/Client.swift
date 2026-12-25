import Foundation
import Security
import WidgetKit

typealias JSON = [String: Any]
enum Issue: Error { case login, unavailable, rejected }

enum Vault {
    // AltStore replaces the team prefix and reports provisioned groups in both bundles.
    static func sharedFile(_ item: String) throws -> URL? {
        guard let groups = Bundle.main.infoDictionary?["ALTAppGroups"] as? [String] else { return nil }
        guard let group = groups.first(where: { $0.contains("group.com.pinkzd.PinkPunkHome") }),
              let directory = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group)
        else { throw Issue.unavailable }
        return directory.appendingPathComponent("pp-" + item + ".json")
    }
    static func query(_ item: String) throws -> JSON {
        guard let group = Bundle.main.object(forInfoDictionaryKey: "SharedGroup") as? String,
              !group.contains("$") else { throw Issue.unavailable }
        return [kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: "pinkpunk.home",
                kSecAttrAccount as String: item, kSecAttrAccessGroup as String: group]
    }
    static func read(_ item: String) -> JSON? {
        do {
            if let file = try sharedFile(item) {
                return try JSONSerialization.jsonObject(with: Data(contentsOf:file)) as? JSON
            }
        } catch { return nil }
        guard var q = try? query(item) else { return nil }
        q[kSecReturnData as String] = true
        var value: CFTypeRef?
        guard SecItemCopyMatching(q as CFDictionary, &value) == errSecSuccess,
              let data = value as? Data else { return nil }
        return (try? JSONSerialization.jsonObject(with: data)) as? JSON
    }
    static func save(_ item: String, _ data: JSON?) throws {
        if var file = try sharedFile(item) {
            guard let data else {
                if FileManager.default.fileExists(atPath:file.path) { try FileManager.default.removeItem(at:file) }
                return
            }
            try JSONSerialization.data(withJSONObject:data).write(to:file,options:[.atomic,.completeFileProtection])
            var flags = URLResourceValues()
            flags.isExcludedFromBackup = true
            try file.setResourceValues(flags)
            return
        }
        var q = try query(item)
        guard let data else {
            let result = SecItemDelete(q as CFDictionary)
            guard result == errSecSuccess || result == errSecItemNotFound else { throw Issue.unavailable }
            return
        }
        let values: JSON = [kSecValueData as String: try JSONSerialization.data(withJSONObject: data),
                            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly]
        var result = SecItemUpdate(q as CFDictionary, values as CFDictionary)
        if result == errSecItemNotFound {
            q.merge(values) { _, new in new }
            result = SecItemAdd(q as CFDictionary, nil)
        }
        guard result == errSecSuccess else { throw Issue.unavailable }
    }
}

enum API {
    static let base = "https://uxjfjziornwxvkctbjro.supabase.co"
    static let key = "sb_publishable_xAo1toB8LtHOqaXBOjpu1w_W6qZdVVN"
    static func call(_ path: String, _ body: JSON?, _ bearer: String? = nil) async throws -> Any {
        guard let url = URL(string: base + path) else { throw Issue.unavailable }
        var req = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 8)
        req.setValue(key, forHTTPHeaderField: "apikey")
        if let bearer { req.setValue("Bearer " + bearer, forHTTPHeaderField: "Authorization") }
        if let body {
            req.httpMethod = "POST"
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = try JSONSerialization.data(withJSONObject: body)
        }
        let (data, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse else { throw Issue.unavailable }
        if http.statusCode == 401 { throw Issue.login }
        guard (200..<300).contains(http.statusCode) else { throw Issue.rejected }
        return try JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed)
    }
    static func login(_ grant: String, _ fields: JSON, previous: String? = nil) async throws -> JSON {
        guard let reply = try await call("/auth/v1/token?grant_type=" + grant, fields) as? JSON,
              let user = reply["user"] as? JSON, let id = user["id"] as? String,
              let access = reply["access_token"] as? String, let refresh = reply["refresh_token"] as? String,
              let expiry = reply["expires_at"] as? Double else { throw Issue.login }
        if let previous, Vault.read("session")?["refresh"] as? String != previous { throw Issue.login }
        let data: JSON = ["uid":id,"access":access,"refresh":refresh,"expiry":expiry]
        try Vault.save("session",data)
        return data
    }
    static func session() async throws -> (String,String) {
        guard var data = Vault.read("session"), let exp = data["expiry"] as? Double,
              let refresh = data["refresh"] as? String else { throw Issue.login }
        if exp < Date().timeIntervalSince1970 + 90 {
            data = try await login("refresh_token",["refresh_token":refresh],previous:refresh)
        }
        guard let id = data["uid"] as? String, let token = data["access"] as? String else { throw Issue.login }
        return (id,token)
    }
    static func rpc(_ token: String, _ op: String, _ args: JSON = [:], request: String = UUID().uuidString) async throws -> JSON {
        guard let result = try await call("/rest/v1/rpc/pp_v1",
            ["op":op,"p":args,"req":request],token) as? JSON else { throw Issue.rejected }
        return result
    }
}
