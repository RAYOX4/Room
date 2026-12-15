//
//  AppDatabase.swift
//  RoomCRUD
//
//  Base de datos local SQLite (equivalente a AppDatabase.java de Room).
//  Usa la librería SQLite3 incluida en iOS, sin dependencias externas
//  ni conexión a internet.
//

import Foundation
import SQLite3

/// Indica a SQLite que copie el texto enlazado (equivale a la macro SQLITE_TRANSIENT de C).
let SQLITE_TRANSIENT = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

enum DatabaseError: Error, LocalizedError {
    case open(String)
    case prepare(String)
    case step(String)

    var errorDescription: String? {
        switch self {
        case .open(let m): return "No se pudo abrir la base de datos: \(m)"
        case .prepare(let m): return "Error al preparar la consulta: \(m)"
        case .step(let m): return "Error al ejecutar la consulta: \(m)"
        }
    }
}

final class AppDatabase {
    static let databaseName = "usuario_database.sqlite"
    static let version: Int32 = 2

    /// Instancia única (patrón singleton, igual que getDatabase() en Android).
    static let shared: AppDatabase = {
        do {
            return try AppDatabase()
        } catch {
            fatalError("\(error.localizedDescription)")
        }
    }()

    private(set) var handle: OpaquePointer?

    private init() throws {
        let fm = FileManager.default
        let dir = try fm.url(for: .applicationSupportDirectory,
                             in: .userDomainMask,
                             appropriateFor: nil,
                             create: true)
        let url = dir.appendingPathComponent(Self.databaseName)

        if sqlite3_open_v2(url.path, &handle,
                           SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE | SQLITE_OPEN_FULLMUTEX,
                           nil) != SQLITE_OK {
            let msg = handle.map { String(cString: sqlite3_errmsg($0)) } ?? "desconocido"
            throw DatabaseError.open(msg)
        }
        try migrate()
    }

    deinit {
        sqlite3_close(handle)
    }

    func userDao() -> UserDao {
        UserDao(db: self)
    }

    // MARK: - Esquema

    /// Crea la tabla. Si la versión del esquema cambia, recrea la base de datos
    /// (equivalente a fallbackToDestructiveMigration()).
    private func migrate() throws {
        let actual = try userVersion()
        if actual != 0 && actual != Self.version {
            try execute("DROP TABLE IF EXISTS usuarios")
        }
        try execute("""
            CREATE TABLE IF NOT EXISTS usuarios (
                id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
                nombre TEXT,
                edad INTEGER NOT NULL,
                archivoPath TEXT
            )
            """)
        try execute("PRAGMA user_version = \(Self.version)")
    }

    private func userVersion() throws -> Int32 {
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(handle, "PRAGMA user_version", -1, &stmt, nil) == SQLITE_OK else {
            throw DatabaseError.prepare(lastError)
        }
        defer { sqlite3_finalize(stmt) }
        return sqlite3_step(stmt) == SQLITE_ROW ? sqlite3_column_int(stmt, 0) : 0
    }

    func execute(_ sql: String) throws {
        if sqlite3_exec(handle, sql, nil, nil, nil) != SQLITE_OK {
            throw DatabaseError.step(lastError)
        }
    }

    var lastError: String {
        String(cString: sqlite3_errmsg(handle))
    }
}
