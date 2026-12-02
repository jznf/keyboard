// Dumps what a macOS keyboard layout produces for every key and modifier
// combination, including dead-key compositions, as plain text lines.
//
//   swift dump_layout.swift <input-source-id | path/to/file.keylayout>
//   swift dump_layout.swift --list
import Carbon
import Foundation

func prop(_ src: TISInputSource, _ key: CFString) -> AnyObject? {
    guard let p = TISGetInputSourceProperty(src, key) else { return nil }
    return Unmanaged<AnyObject>.fromOpaque(p).takeUnretainedValue()
}

func allSources() -> [TISInputSource] {
    (TISCreateInputSourceList(nil, true)?.takeRetainedValue() as? [TISInputSource]) ?? []
}

func esc(_ s: String) -> String {
    if s.isEmpty { return "<none>" }
    return s.unicodeScalars.map { u -> String in
        let printable = u.value > 0x20 && u.value != 0x7F && !(0x80...0xA0).contains(u.value)
        return printable ? String(u) : String(format: "<%04X>", u.value)
    }.joined()
}

let args = CommandLine.arguments
guard args.count == 2 else {
    FileHandle.standardError.write("usage: dump_layout.swift <source-id | file.keylayout | --list>\n".data(using: .utf8)!)
    exit(2)
}

if args[1] == "--list" {
    for s in allSources() {
        guard let id = prop(s, kTISPropertyInputSourceID) as? String, id.contains("keylayout") else { continue }
        let name = prop(s, kTISPropertyLocalizedName) as? String ?? "?"
        let ascii = prop(s, kTISPropertyInputSourceIsASCIICapable) as? Bool ?? false
        let enabled = prop(s, kTISPropertyInputSourceIsEnabled) as? Bool ?? false
        print("\(id)\t\(name)\tascii=\(ascii)\tenabled=\(enabled)")
    }
    exit(0)
}

var wanted = args[1]
if wanted.hasSuffix(".keylayout") {
    // A file: make sure the system knows about it, then find it by name.
    let url = URL(fileURLWithPath: wanted)
    TISRegisterInputSource(url as CFURL)
    let xml = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
    guard let r = xml.range(of: #"<keyboard[^>]*\sname="([^"]+)""#, options: .regularExpression),
          let n = xml[r].range(of: #"name="[^"]+""#, options: .regularExpression) else {
        FileHandle.standardError.write("cannot read layout name from \(wanted)\n".data(using: .utf8)!)
        exit(1)
    }
    wanted = String(xml[r][n].dropFirst(6).dropLast(1))
}

guard let src = allSources().first(where: {
    (prop($0, kTISPropertyInputSourceID) as? String) == wanted
        || ((prop($0, kTISPropertyLocalizedName) as? String) == wanted
            && ((prop($0, kTISPropertyInputSourceID) as? String) ?? "").contains("keylayout"))
}) else {
    FileHandle.standardError.write("input source not found: \(wanted)\n".data(using: .utf8)!)
    exit(1)
}
guard let data = prop(src, kTISPropertyUnicodeKeyLayoutData) as? Data else {
    FileHandle.standardError.write("no layout data for: \(wanted)\n".data(using: .utf8)!)
    exit(1)
}

let kbdType = UInt32(LMGetKbdType())
let modNames: [(UInt32, String)] = [(1, "cmd"), (2, "shift"), (4, "caps"), (8, "opt"), (16, "ctrl")]
func modName(_ m: UInt32) -> String {
    let n = modNames.filter { m & $0.0 != 0 }.map { $0.1 }.joined(separator: "+")
    return n.isEmpty ? "none" : n
}

data.withUnsafeBytes { raw in
    let layout = raw.bindMemory(to: UCKeyboardLayout.self).baseAddress!
    func tr(_ key: UInt16, _ mods: UInt32, _ dead: inout UInt32) -> String {
        var chars = [UniChar](repeating: 0, count: 16)
        var len = 0
        UCKeyTranslate(layout, key, UInt16(kUCKeyActionDown), mods, kbdType, 0, &dead, 16, &len, &chars)
        return String(utf16CodeUnits: chars, count: len)
    }

    var deadKeys: [(UInt16, UInt32)] = []
    for mods in UInt32(0)..<32 {
        for key in UInt16(0)..<128 {
            var dead: UInt32 = 0
            let out = tr(key, mods, &dead)
            if out.isEmpty && dead != 0 {
                print("\(modName(mods))\t\(key)\tDEAD")
                deadKeys.append((key, mods))
            } else {
                print("\(modName(mods))\t\(key)\t\(esc(out))")
            }
        }
    }
    // Dead keys: what each following key produces (no modifier, shift, caps, option, option+shift).
    for (dkey, dmods) in deadKeys {
        for mods2 in [UInt32(0), 2, 4, 8, 10] {
            for key in UInt16(0)..<128 {
                var dead: UInt32 = 0
                _ = tr(dkey, dmods, &dead)
                let out = tr(key, mods2, &dead)
                let tail = out.isEmpty && dead != 0 ? "DEAD" : esc(out)
                print("dead[\(modName(dmods)) \(dkey)]\t\(modName(mods2))\t\(key)\t\(tail)")
            }
        }
    }
}
