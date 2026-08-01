console.log("=".repeat(60));
console.log("PRACTICO 7 - NIVEL 3 - FUNCIONES COMPLEJAS");
console.log("=".repeat(60));

// EJERCICIO 1
console.log("\nEJERCICIO 1: Funcion userIdGeneratedByUser (simulado)");
console.log("-".repeat(40));
console.log("NOTA: Esta funcion usa prompt(), comentada para evitar ventanas emergentes");
console.log("Version de demostracion con parametros:");

function userIdGeneratedByUser(numChars, numIds) {
    // Simulacion sin prompt
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    const ids = [];
    
    for (let i = 0; i < numIds; i++) {
        let id = '';
        for (let j = 0; j < numChars; j++) {
            id += chars.charAt(Math.floor(Math.random() * chars.length));
        }
        ids.push(id);
    }
    
    return ids.join('\n');
}

console.log("5 caracteres, 5 IDs:");
console.log(userIdGeneratedByUser(5, 5));
console.log("\n16 caracteres, 5 IDs:");
console.log(userIdGeneratedByUser(16, 5));

// EJERCICIO 2
console.log("\nEJERCICIO 2: Funcion rgbColorGenerator");
console.log("-".repeat(40));

function rgbColorGenerator() {
    const r = Math.floor(Math.random() * 256);
    const g = Math.floor(Math.random() * 256);
    const b = Math.floor(Math.random() * 256);
    return "rgb(" + r + "," + g + "," + b + ")";
}

console.log(rgbColorGenerator());
console.log(rgbColorGenerator());
console.log(rgbColorGenerator());

// EJERCICIO 3
console.log("\nEJERCICIO 3: Funcion arrayOfHexaColors");
console.log("-".repeat(40));

function arrayOfHexaColors(cantidad) {
    const colors = [];
    const chars = '0123456789abcdef';
    
    for (let i = 0; i < cantidad; i++) {
        let color = '#';
        for (let j = 0; j < 6; j++) {
            color += chars.charAt(Math.floor(Math.random() * chars.length));
        }
        colors.push(color);
    }
    
    return colors;
}

console.log(arrayOfHexaColors(3));
console.log(arrayOfHexaColors(5));

// EJERCICIO 4
console.log("\nEJERCICIO 4: Funcion arrayOfRgbColors");
console.log("-".repeat(40));

function arrayOfRgbColors(cantidad) {
    const colors = [];
    
    for (let i = 0; i < cantidad; i++) {
        const r = Math.floor(Math.random() * 256);
        const g = Math.floor(Math.random() * 256);
        const b = Math.floor(Math.random() * 256);
        colors.push("rgb(" + r + "," + g + "," + b + ")");
    }
    
    return colors;
}

console.log(arrayOfRgbColors(3));
console.log(arrayOfRgbColors(5));

// EJERCICIO 5
console.log("\nEJERCICIO 5: Funcion convertHexaToRgb");
console.log("-".repeat(40));

function convertHexaToRgb(hexa) {
    // Eliminar el # si existe
    hexa = hexa.replace('#', '');
    
    // Convertir a decimal
    const r = parseInt(hexa.substring(0, 2), 16);
    const g = parseInt(hexa.substring(2, 4), 16);
    const b = parseInt(hexa.substring(4, 6), 16);
    
    return "rgb(" + r + "," + g + "," + b + ")";
}

console.log(convertHexaToRgb('#a3e12f'));
console.log(convertHexaToRgb('#ff5733'));
console.log(convertHexaToRgb('#00ff00'));

// EJERCICIO 6
console.log("\nEJERCICIO 6: Funcion convertRgbToHexa");
console.log("-".repeat(40));

function convertRgbToHexa(rgb) {
    // Extraer los numeros del rgb
    const valores = rgb.match(/\d+/g);
    const r = parseInt(valores[0]);
    const g = parseInt(valores[1]);
    const b = parseInt(valores[2]);
    
    // Convertir a hexadecimal
    const hexR = r.toString(16).padStart(2, '0');
    const hexG = g.toString(16).padStart(2, '0');
    const hexB = b.toString(16).padStart(2, '0');
    
    return '#' + hexR + hexG + hexB;
}

console.log(convertRgbToHexa('rgb(163,225,47)'));
console.log(convertRgbToHexa('rgb(255,87,51)'));
console.log(convertRgbToHexa('rgb(0,255,0)'));

// EJERCICIO 7
console.log("\nEJERCICIO 7: Funcion generateColors");
console.log("-".repeat(40));

function generateColors(tipo, cantidad) {
    if (tipo === 'hexa') {
        const colors = arrayOfHexaColors(cantidad);
        return cantidad === 1 ? colors[0] : colors;
    } else if (tipo === 'rgb') {
        const colors = arrayOfRgbColors(cantidad);
        return cantidad === 1 ? colors[0] : colors;
    }
    return [];
}

console.log(generateColors("hexa", 3));
console.log(generateColors("hexa", 1));
console.log(generateColors("rgb", 3));
console.log(generateColors("rgb", 1));

// EJERCICIO 8
console.log("\nEJERCICIO 8: Funcion shuffleArray");
console.log("-".repeat(40));

function shuffleArray(arr) {
    const shuffled = [...arr];
    
    for (let i = shuffled.length - 1; i > 0; i--) {
        const j = Math.floor(Math.random() * (i + 1));
        const temp = shuffled[i];
        shuffled[i] = shuffled[j];
        shuffled[j] = temp;
    }
    
    return shuffled;
}

console.log("Original: [1, 2, 3, 4, 5]");
console.log("Mezclado: " + shuffleArray([1, 2, 3, 4, 5]));
console.log("Mezclado: " + shuffleArray([1, 2, 3, 4, 5]));

// EJERCICIO 9
console.log("\nEJERCICIO 9: Funcion factorial");
console.log("-".repeat(40));

function factorial(n) {
    if (n === 0 || n === 1) {
        return 1;
    }
    let result = 1;
    for (let i = 2; i <= n; i++) {
        result *= i;
    }
    return result;
}

console.log("Factorial de 5: " + factorial(5));
console.log("Factorial de 7: " + factorial(7));
console.log("Factorial de 10: " + factorial(10));

// EJERCICIO 10
console.log("\nEJERCICIO 10: Funcion isEmpty");
console.log("-".repeat(40));

function isEmpty(param) {
    if (param === null || param === undefined) {
        return true;
    }
    if (typeof param === 'string' && param.trim() === '') {
        return true;
    }
    if (Array.isArray(param) && param.length === 0) {
        return true;
    }
    if (typeof param === 'object' && Object.keys(param).length === 0) {
        return true;
    }
    return false;
}

console.log("isEmpty(''): " + isEmpty(''));
console.log("isEmpty([]): " + isEmpty([]));
console.log("isEmpty({}): " + isEmpty({}));
console.log("isEmpty('hola'): " + isEmpty('hola'));
console.log("isEmpty([1, 2]): " + isEmpty([1, 2]));

// EJERCICIO 11
console.log("\nEJERCICIO 11: Funcion sum con argumentos variables");
console.log("-".repeat(40));

function sum() {
    let total = 0;
    for (let i = 0; i < arguments.length; i++) {
        total += arguments[i];
    }
    return total;
}

console.log("sum(1, 2, 3): " + sum(1, 2, 3));
console.log("sum(1, 2, 3, 4, 5): " + sum(1, 2, 3, 4, 5));
console.log("sum(10, 20, 30, 40): " + sum(10, 20, 30, 40));

// EJERCICIO 12
console.log("\nEJERCICIO 12: Funcion sumOfArrayItems");
console.log("-".repeat(40));

function sumOfArrayItems(arr) {
    // Verificar si todos son numeros
    for (let i = 0; i < arr.length; i++) {
        if (typeof arr[i] !== 'number') {
            return "Error: Todos los elementos deben ser numeros";
        }
    }
    
    let total = 0;
    for (let i = 0; i < arr.length; i++) {
        total += arr[i];
    }
    return total;
}

console.log(sumOfArrayItems([1, 2, 3, 4, 5]));
console.log(sumOfArrayItems([10, 20, 30]));
console.log(sumOfArrayItems([1, 2, 'tres', 4]));

// EJERCICIO 13
console.log("\nEJERCICIO 13: Funcion average");
console.log("-".repeat(40));

function average(arr) {
    // Verificar si todos son numeros
    for (let i = 0; i < arr.length; i++) {
        if (typeof arr[i] !== 'number') {
            return "Error: Todos los elementos deben ser numeros";
        }
    }
    
    if (arr.length === 0) {
        return 0;
    }
    
    let total = 0;
    for (let i = 0; i < arr.length; i++) {
        total += arr[i];
    }
    return total / arr.length;
}

console.log("Promedio de [1, 2, 3, 4, 5]: " + average([1, 2, 3, 4, 5]));
console.log("Promedio de [10, 20, 30]: " + average([10, 20, 30]));
console.log(average([1, 2, 'tres', 4]));

// EJERCICIO 14
console.log("\nEJERCICIO 14: Funcion modifyArray");
console.log("-".repeat(40));

function modifyArray(arr) {
    if (arr.length < 5) {
        return 'elemento no encontrado';
    }
    
    const newArr = [...arr];
    newArr[4] = newArr[4].toUpperCase();
    return newArr;
}

console.log(modifyArray(['Avocado', 'Tomato', 'Potato', 'Mango', 'Lemon', 'Carrot']));
console.log(modifyArray(['Google', 'Facebook', 'Apple', 'Amazon', 'Microsoft', 'IBM']));
console.log(modifyArray(['Google', 'Facebook', 'Apple', 'Amazon']));

// EJERCICIO 15
console.log("\nEJERCICIO 15: Funcion isPrime");
console.log("-".repeat(40));

function isPrime(num) {
    if (num < 2) return false;
    for (let i = 2; i <= Math.sqrt(num); i++) {
        if (num % i === 0) return false;
    }
    return true;
}

console.log("isPrime(7): " + isPrime(7));
console.log("isPrime(10): " + isPrime(10));
console.log("isPrime(17): " + isPrime(17));
console.log("isPrime(20): " + isPrime(20));

// EJERCICIO 16
console.log("\nEJERCICIO 16: Funcion areAllUnique");
console.log("-".repeat(40));

function areAllUnique(arr) {
    for (let i = 0; i < arr.length; i++) {
        for (let j = i + 1; j < arr.length; j++) {
            if (arr[i] === arr[j]) {
                return false;
            }
        }
    }
    return true;
}

console.log("areAllUnique([1, 2, 3, 4]): " + areAllUnique([1, 2, 3, 4]));
console.log("areAllUnique([1, 2, 2, 4]): " + areAllUnique([1, 2, 2, 4]));
console.log("areAllUnique(['a', 'b', 'c']): " + areAllUnique(['a', 'b', 'c']));

// EJERCICIO 17
console.log("\nEJERCICIO 17: Funcion areAllSameType");
console.log("-".repeat(40));

function areAllSameType(arr) {
    if (arr.length === 0) return true;
    
    const firstType = typeof arr[0];
    for (let i = 1; i < arr.length; i++) {
        if (typeof arr[i] !== firstType) {
            return false;
        }
    }
    return true;
}

console.log("areAllSameType([1, 2, 3]): " + areAllSameType([1, 2, 3]));
console.log("areAllSameType([1, '2', 3]): " + areAllSameType([1, '2', 3]));
console.log("areAllSameType(['a', 'b', 'c']): " + areAllSameType(['a', 'b', 'c']));

// EJERCICIO 18
console.log("\nEJERCICIO 18: Funcion isValidVariable");
console.log("-".repeat(40));

function isValidVariable(varName) {
    // No puede empezar con numero
    if (/^\d/.test(varName)) {
        return false;
    }
    
    // Solo puede contener letras, numeros, $ y _
    if (!/^[a-zA-Z_$][a-zA-Z0-9_$]*$/.test(varName)) {
        return false;
    }
    
    return true;
}

console.log("isValidVariable('nombre'): " + isValidVariable('nombre'));
console.log("isValidVariable('_nombre'): " + isValidVariable('_nombre'));
console.log("isValidVariable('$nombre'): " + isValidVariable('$nombre'));
console.log("isValidVariable('1nombre'): " + isValidVariable('1nombre'));
console.log("isValidVariable('nom-bre'): " + isValidVariable('nom-bre'));

// EJERCICIO 19
console.log("\nEJERCICIO 19: Funcion sevenRandomNumbers");
console.log("-".repeat(40));

function sevenRandomNumbers() {
    const numbers = [];
    
    while (numbers.length < 7) {
        const num = Math.floor(Math.random() * 10);
        if (!numbers.includes(num)) {
            numbers.push(num);
        }
    }
    
    return numbers;
}

console.log(sevenRandomNumbers());
console.log(sevenRandomNumbers());
console.log(sevenRandomNumbers());

// EJERCICIO 20
console.log("\nEJERCICIO 20: Funcion reverseCountries");
console.log("-".repeat(40));

const countries = ["Albania", "Bolivia", "Canada", "Denmark", "Ethiopia"];

function reverseCountries(arr) {
    const copy = [...arr];
    const reversed = [];
    
    for (let i = copy.length - 1; i >= 0; i--) {
        reversed.push(copy[i]);
    }
    
    return reversed;
}

console.log("Original: " + countries);
console.log("Invertido: " + reverseCountries(countries));
console.log("Original (sin cambios): " + countries);

console.log("\n" + "=".repeat(60));
console.log("TODOS LOS EJERCICIOS COMPLETADOS");
console.log("=".repeat(60));
