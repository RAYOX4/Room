//
//  User.swift
//  RoomCRUD
//
//  Entidad de la tabla "usuarios" (equivalente a User.java con @Entity).
//

import Foundation

struct User: Identifiable, Equatable {
    /// Clave primaria autoincremental. 0 = aún no insertado.
    var id: Int
    var nombre: String
    var edad: Int
    /// Ruta del archivo asociado, relativa al directorio Documents de la app
    /// (por ejemplo "archivos_usuarios/archivo_1794976147384.pdf"). Cadena vacía = sin archivo.
    var archivoPath: String

    init(id: Int = 0, nombre: String, edad: Int, archivoPath: String = "") {
        self.id = id
        self.nombre = nombre
        self.edad = edad
        self.archivoPath = archivoPath
    }
}
