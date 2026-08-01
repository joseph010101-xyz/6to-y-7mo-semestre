console.log("FUNCION ANALIZAR DATOS DE CONTACTO");
//Joseph Flores Garcia 223007021
// Cadena de ejemplo
const cadena = "Nombre: Juan Perez, Edad: 30, Correo: juan@example.com, Telefono: 555-1234";
// Funcion para analizar datos de contacto
function analizarDatosContacto(cadenaTexto) {
    // Crear objeto vacio para almacenar los datos
    const contacto = {};
    
    // Dividir la cadena por comas
    const partes = cadenaTexto.split(',');
    
    // Procesar cada parte
    for (let i = 0; i < partes.length; i++) {
        // Eliminar espacios en blanco al inicio y final
        const parte = partes[i].trim();
        
        // Dividir por dos puntos
        const elementos = parte.split(':');
        
        if (elementos.length === 2) {
            // Obtener clave y valor
            let clave = elementos[0].trim().toLowerCase();
            let valor = elementos[1].trim();
            
            // Convertir edad a numero si es el caso
            if (clave === 'edad') {
                valor = parseInt(valor);
            }
            
            // Agregar al objeto
            contacto[clave] = valor;
        }
    }
    return contacto;
}
// Probar la funcion
console.log("\nCadena de entrada:");
console.log(cadena);

console.log("\nObjeto resultante:");
const resultado = analizarDatosContacto(cadena);
console.log(resultado);

console.log("\nAccediendo a propiedades individuales:");
console.log("Nombre: " + resultado.nombre);
console.log("Edad: " + resultado.edad);
console.log("Correo: " + resultado.correo);
console.log("Telefono: " + resultado.telefono);

// Probar con otro ejemplo
console.log("\n" + "-".repeat(60));
console.log("Otro ejemplo:");
const cadena2 = "Nombre: Maria Lopez, Edad: 25, Correo: maria@test.com, Telefono: 555-5678";
console.log("\nCadena de entrada:");
console.log(cadena2);

const resultado2 = analizarDatosContacto(cadena2);
console.log("\nObjeto resultante:");
console.log(resultado2);

console.log("\n" + "=".repeat(60));
console.log("FUNCION COMPLETADA");
console.log("=".repeat(60));