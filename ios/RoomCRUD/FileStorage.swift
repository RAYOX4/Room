//
//  FileStorage.swift
//  RoomCRUD
//
//  Copia el archivo elegido por el usuario al almacenamiento interno de la app
//  (equivalente a copiarArchivoAAlmacenamientoInterno() de MainActivity).
//

import Foundation

enum FileStorage {
    static let carpeta = "archivos_usuarios"

    /// Directorio Documents del sandbox de la app (equivalente a getFilesDir()).
    static var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    /// Copia el archivo a Documents/archivos_usuarios/archivo_<milisegundos>[.ext]
    /// y devuelve la ruta relativa que se guarda en la base de datos.
    ///
    /// Se guarda la ruta relativa porque en iOS la ruta absoluta del contenedor
    /// de la app puede cambiar tras una actualización o reinstalación.
    static func copiarArchivoAAlmacenamientoInterno(desde origen: URL) throws -> String {
        let accesoConcedido = origen.startAccessingSecurityScopedResource()
        defer {
            if accesoConcedido { origen.stopAccessingSecurityScopedResource() }
        }

        let fm = FileManager.default
        let dir = documentsURL.appendingPathComponent(carpeta, isDirectory: true)
        if !fm.fileExists(atPath: dir.path) {
            try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        }

        let millis = Int64(Date().timeIntervalSince1970 * 1000)
        var nombre = "archivo_\(millis)"
        if !origen.pathExtension.isEmpty {
            nombre += ".\(origen.pathExtension)"
        }

        let destino = dir.appendingPathComponent(nombre)
        if fm.fileExists(atPath: destino.path) {
            try fm.removeItem(at: destino)
        }
        try fm.copyItem(at: origen, to: destino)

        return "\(carpeta)/\(nombre)"
    }

    /// Convierte la ruta relativa guardada en la base de datos en la ruta absoluta actual.
    static func rutaAbsoluta(_ relativa: String) -> String {
        guard !relativa.isEmpty else { return "" }
        return documentsURL.appendingPathComponent(relativa).path
    }
}
