// 10. Función de orden superior
// Función que recibe dos números y una función, y aplica la función a esos números

function operar(num1, num2, funcion) {
    return funcion(num1, num2);
}

// Ejemplos de uso:

// Funciones que podemos pasar como parámetro
const sumar = (a, b) => a + b;
const restar = (a, b) => a - b;
const multiplicar = (a, b) => a * b;
const dividir = (a, b) => a / b;

// Probando la función operar
console.log("Suma: " + operar(10, 5, sumar));           // 15
console.log("Resta: " + operar(10, 5, restar));         // 5
console.log("Multiplicación: " + operar(10, 5, multiplicar)); // 50
console.log("División: " + operar(10, 5, dividir));     // 2

// ============================================
// Otra función de orden superior (retorna una función)
// ============================================

function multiplicador(factor) {
    return function(numero) {
        return numero * factor;
    };
}

// Ejemplos de uso:
const duplicar = multiplicador(2);   // Retorna una función que multiplica por 2
const triplicar = multiplicador(3);  // Retorna una función que multiplica por 3

console.log("Duplicar 5: " + duplicar(5));    // 10
console.log("Triplicar 5: " + triplicar(5));  // 15

// ============================================
// 11. Desestructuración
// ============================================

const usuario = {
    nombre: "Laura",
    edad: 25,
    direccion: { ciudad: "Madrid", pais: "España" }
};

// Extrae en variables: nombre, edad, ciudad
const { nombre, edad, direccion: { ciudad } } = usuario;

console.log("Nombre: " + nombre);   // Laura
console.log("Edad: " + edad);       // 25
console.log("Ciudad: " + ciudad);   // Madrid

// ============================================
// 12. Bucles
// ============================================

// Imprime los números del 1 al 20, pero solo los pares
console.log("Números pares del 1 al 20:");
for (let i = 2; i <= 20; i += 2) {
    console.log(i);
}

// ============================================
// 13. Sistema básico de gestión de productos
// ============================================

// Array de productos (cada producto es un objeto con id, nombre y precio)
const productos = [
    { id: 1, nombre: "Laptop", precio: 1200 },
    { id: 2, nombre: "Mouse", precio: 25 },
    { id: 3, nombre: "Teclado", precio: 75 },
    { id: 4, nombre: "Monitor", precio: 300 },
    { id: 5, nombre: "Auriculares", precio: 50 }
];

// Función buscarProducto(id) - retorna el producto o lanza un error si no existe
function buscarProducto(id) {
    const producto = productos.find(p => p.id === id);
    if (!producto) {
        throw new Error(`Producto con id ${id} no encontrado`);
    }
    return producto;
}

// Usar try/catch para manejar el error al llamar la función
try {
    const productoEncontrado = buscarProducto(2);
    // Usar desestructuración para obtener nombre y precio
    const { nombre, precio } = productoEncontrado;
    console.log(`Producto encontrado: ${nombre}, Precio: $${precio}`);
} catch (error) {
    console.log("Error: " + error.message);
}

// Intentar buscar un producto que no existe
try {
    const productoInexistente = buscarProducto(99);
    console.log(productoInexistente);
} catch (error) {
    console.log("Error: " + error.message);
}

// Usar map() para crear un array nuevo solo con los nombres de los productos
const nombresProductos = productos.map(producto => producto.nombre);
console.log("Nombres de productos:", nombresProductos);

// Usar un bucle para mostrar todos los productos en la consola
console.log("Lista de todos los productos:");
for (const producto of productos) {
    console.log(`ID: ${producto.id}, Nombre: ${producto.nombre}, Precio: $${producto.precio}`);
}
