console.log("REINGENIERIA 2 - ANALIZAR LISTA DE COMPRAS");
//Joseph Flores Garcia  223007021
const listaDeCompras = "Manzanas 5, Platanos 3, Leche 2, Pan 1, Huevos 12";
function analizarListaDeCompras(cadenaTexto) {
    // Objeto que vamos a retornar
    const resultado = {
        totalItems: 0,
        items: []
    };
    // Dividir la cadena por comas
    const productos = cadenaTexto.split(',');
    // Variable para contar el total de items
    let total = 0;
    // Procesar cada producto
    for (let i = 0; i < productos.length; i++) {
        const producto = productos[i].trim();
        // Dividir por espacios para separar nombre y cantidad
        const partes = producto.split(' ');
        // La ultima parte es la cantidad
        const cantidad = parseInt(partes[partes.length - 1]);
        // El nombre es todo lo demas (unir las partes excepto la ultima)
        let nombre = '';
        for (let j = 0; j < partes.length - 1; j++) {
            if (j > 0) nombre += ' ';
            nombre += partes[j];
        }
        // Agregar al array de items
        resultado.items.push({
            nombre: nombre,
            cantidad: cantidad
        });
        // Sumar al total
        total += cantidad;
    }
    // Establecer el total de items
    resultado.totalItems = total;
    return resultado;
}
const resultado = analizarListaDeCompras(listaDeCompras);
console.log(resultado);

// Probar la funcion
console.log("\nCadena de entrada:");
console.log(listaDeCompras);

console.log("\nObjeto resultante:");


console.log("\n" + "-".repeat(60));
console.log("INFORMACION DETALLADA:");
console.log("-".repeat(60));

console.log("\nTotal de items en la lista: " + resultado.totalItems);

console.log("\nItems individuales:");
for (let i = 0; i < resultado.items.length; i++) {
    console.log("  - " + resultado.items[i].nombre + ": " + resultado.items[i].cantidad);
}

// Mostrar en formato de tabla (mas visual)
console.log("TABLA DE PRODUCTOS:");
console.log("-".repeat(60));
console.table(resultado.items);

// Ejemplo 2
console.log("\n" + "=".repeat(60));
console.log("SEGUNDO EJEMPLO:");
console.log("=".repeat(60));

const listaDeCompras2 = "Arroz 2, Frijoles 3, Azucar 1, Sal 1, Aceite 2";

console.log("\nCadena de entrada:");
console.log(listaDeCompras2);

const resultado2 = analizarListaDeCompras(listaDeCompras2);

console.log("\nObjeto resultante:");
console.log(resultado2);

console.log("\nTotal de items: " + resultado2.totalItems);
console.table(resultado2.items);
console.log("ANALISIS COMPLETADO");