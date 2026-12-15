//
//  UserDao.swift
//  RoomCRUD
//
//  Operaciones CRUD sobre la tabla "usuarios" (equivalente a UserDao.java).
//  Los métodos son síncronos: se llaman desde una cola en segundo plano,
//  igual que el ExecutorService de la versión Android.
//

import Foundation
import SQLite3

struct UserDao {
    let db: AppDatabase

    /// INSERT OR REPLACE (OnConflictStrategy.REPLACE). El id se genera automáticamente.
    func insertUser(_ user: User) throws {
        try run("INSERT OR REPLACE INTO usuarios (nombre, edad, archivoPath) VALUES (?, ?, ?)") { stmt in
            sqlite3_bind_text(stmt, 1, user.nombre, -1, SQLITE_TRANSIENT)
            sqlite3_bind_int64(stmt, 2, Int64(user.edad))
            sqlite3_bind_text(stmt, 3, user.archivoPath, -1, SQLITE_TRANSIENT)
        }
    }

    /// UPDATE por clave primaria. Devuelve el número de filas modificadas.
    @discardableResult
    func updateUser(_ user: User) throws -> Int {
        try run("UPDATE usuarios SET nombre = ?, edad = ?, archivoPath = ? WHERE id = ?") { stmt in
            sqlite3_bind_text(stmt, 1, user.nombre, -1, SQLITE_TRANSIENT)
            sqlite3_bind_int64(stmt, 2, Int64(user.edad))
            sqlite3_bind_text(stmt, 3, user.archivoPath, -1, SQLITE_TRANSIENT)
            sqlite3_bind_int64(stmt, 4, Int64(user.id))
        }
        return Int(sqlite3_changes(db.handle))
    }

    @discardableResult
    func deleteUser(_ user: User) throws -> Int {
        try deleteUserById(user.id)
    }

    /// DELETE FROM usuarios WHERE id = :userId. Devuelve el número de filas eliminadas.
    @discardableResult
    func deleteUserById(_ userId: Int) throws -> Int {
        try run("DELETE FROM usuarios WHERE id = ?") { stmt in
            sqlite3_bind_int64(stmt, 1, Int64(userId))
        }
        return Int(sqlite3_changes(db.handle))
    }

    /// SELECT * FROM usuarios ORDER BY id ASC
    func getAllUsers() throws -> [User] {
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db.handle,
                                 "SELECT id, nombre, edad, archivoPath FROM usuarios ORDER BY id ASC",
                                 -1, &stmt, nil) == SQLITE_OK else {
            throw DatabaseError.prepare(db.lastError)
        }
        defer { sqlite3_finalize(stmt) }

        var lista: [User] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            lista.append(User(
                id: Int(sqlite3_column_int64(stmt, 0)),
                nombre: Self.text(stmt, 1),
                edad: Int(sqlite3_column_int64(stmt, 2)),
                archivoPath: Self.text(stmt, 3)
            ))
        }
        return lista
    }

    // MARK: - Utilidades

    private func run(_ sql: String, bind: (OpaquePointer?) -> Void) throws {
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db.handle, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw DatabaseError.prepare(db.lastError)
        }
        defer { sqlite3_finalize(stmt) }
        bind(stmt)
        guard sqlite3_step(stmt) == SQLITE_DONE else {
            throw DatabaseError.step(db.lastError)
        }
    }

    private static func text(_ stmt: OpaquePointer?, _ index: Int32) -> String {
        guard let c = sqlite3_column_text(stmt, index) else { return "" }
        return String(cString: c)
    }
}
