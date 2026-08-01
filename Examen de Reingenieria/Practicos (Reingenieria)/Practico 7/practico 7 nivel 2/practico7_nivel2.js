console.log("=".repeat(60));
console.log("PRACTICO 7 - NIVEL 2 - FUNCIONES AVANZADAS");
console.log("=".repeat(60));

// EJERCICIO 1
console.log("\nEJERCICIO 1: Funcion solveLinEquation");
console.log("-".repeat(40));

function solveLinEquation(a, b, c) {
    // ax + by + c = 0
    // Resolviendo para x cuando y = 0: ax + c = 0 => x = -c/a
    if (a === 0) {
        return "No se puede resolver, a no puede ser 0";
    }
    const x = -c / a;
    return "x = " + x;
}

console.log(solveLinEquation(2, 0, -6)); // 2x - 6 = 0 => x = 3
console.log(solveLinEquation(3, 0, 9));  // 3x + 9 = 0 => x = -3

// EJERCICIO 2
console.log("\nEJERCICIO 2: Funcion solveQuadEquation");
console.log("-".repeat(40));

function solveQuadEquation(a, b, c) {
    if (a === undefined || a === 0) {
        return "{0}";
    }
    
    // Formula cuadratica: x = (-b +/- sqrt(b^2 - 4ac)) / 2a
    const discriminant = b * b - 4 * a * c;
    
    if (discriminant > 0) {
        const x1 = (-b + Math.sqrt(discriminant)) / (2 * a);
        const x2 = (-b - Math.sqrt(discriminant)) / (2 * a);
        return "{" + x1 + ", " + x2 + "}";
    } else if (discriminant === 0) {
        const x = -b / (2 * a);
        return "{" + x + "}";
    } else {
        return "No tiene soluciones reales";
    }
}

console.log(solveQuadEquation());
console.log(solveQuadEquation(1, 4, 4));
console.log(solveQuadEquation(1, -1, -2));
console.log(solveQuadEquation(1, 7, 12));
console.log(solveQuadEquation(1, 0, -4));
console.log(solveQuadEquation(1, -1, 0));

// EJERCICIO 3
console.log("\nEJERCICIO 3: Funcion printArray");
console.log("-".repeat(40));

function printArray(arr) {
    for (let i = 0; i < arr.length; i++) {
        console.log(arr[i]);
    }
}

printArray([1, 2, 3, 4, 5]);
printArray(["A", "B", "C"]);

// EJERCICIO 4
console.log("\nEJERCICIO 4: Funcion showDateTime");
console.log("-".repeat(40));

function showDateTime() {
    const now = new Date();
    const day = String(now.getDate()).padStart(2, '0');
    const month = String(now.getMonth() + 1).padStart(2, '0');
    const year = now.getFullYear();
    const hours = String(now.getHours()).padStart(2, '0');
    const minutes = String(now.getMinutes()).padStart(2, '0');
    
    return day + "/" + month + "/" + year + " " + hours + ":" + minutes;
}

console.log(showDateTime());

// EJERCICIO 5
console.log("\nEJERCICIO 5: Funcion swapValues");
console.log("-".repeat(40));

function swapValues(x, y) {
    console.log("Antes: x = " + x + ", y = " + y);
    const temp = x;
    x = y;
    y = temp;
    console.log("Despues: x = " + x + ", y = " + y);
}

swapValues(3, 4);
swapValues(4, 5);

// EJERCICIO 6
console.log("\nEJERCICIO 6: Funcion reverseArray");
console.log("-".repeat(40));

function reverseArray(arr) {
    const reversed = [];
    for (let i = arr.length - 1; i >= 0; i--) {
        reversed.push(arr[i]);
    }
    return reversed;
}

console.log(reverseArray([1, 2, 3, 4, 5]));
console.log(reverseArray(["A", "B", "C"]));

// EJERCICIO 7
console.log("\nEJERCICIO 7: Funcion capitalizeArray");
console.log("-".repeat(40));

function capitalizeArray(arr) {
    const capitalized = [];
    for (let i = 0; i < arr.length; i++) {
        capitalized.push(arr[i].toUpperCase());
    }
    return capitalized;
}

console.log(capitalizeArray(["hola", "mundo", "javascript"]));
console.log(capitalizeArray(["bolivia", "santa cruz"]));

// EJERCICIO 8
console.log("\nEJERCICIO 8: Funcion addItem");
console.log("-".repeat(40));

let myArray = [1, 2, 3];

function addItem(item) {
    myArray.push(item);
    return myArray;
}

console.log(addItem(4));
console.log(addItem(5));

// EJERCICIO 9
console.log("\nEJERCICIO 9: Funcion removeItem");
console.log("-".repeat(40));

let myArray2 = [1, 2, 3, 4, 5];

function removeItem(index) {
    if (index >= 0 && index < myArray2.length) {
        myArray2.splice(index, 1);
    }
    return myArray2;
}

console.log("Array original: " + [1, 2, 3, 4, 5]);
console.log(removeItem(2)); // Elimina el elemento en index 2

// EJERCICIO 10
console.log("\nEJERCICIO 10: Funcion sumOfNumbers");
console.log("-".repeat(40));

function sumOfNumbers(n) {
    let sum = 0;
    for (let i = 0; i <= n; i++) {
        sum += i;
    }
    return sum;
}

console.log("Suma de 0 a 10: " + sumOfNumbers(10));
console.log("Suma de 0 a 100: " + sumOfNumbers(100));

// EJERCICIO 11
console.log("\nEJERCICIO 11: Funcion sumOfOdds");
console.log("-".repeat(40));

function sumOfOdds(n) {
    let sum = 0;
    for (let i = 0; i <= n; i++) {
        if (i % 2 !== 0) {
            sum += i;
        }
    }
    return sum;
}

console.log("Suma de impares de 0 a 10: " + sumOfOdds(10));
console.log("Suma de impares de 0 a 100: " + sumOfOdds(100));

// EJERCICIO 12
console.log("\nEJERCICIO 12: Funcion sumOfEven");
console.log("-".repeat(40));

function sumOfEven(n) {
    let sum = 0;
    for (let i = 0; i <= n; i++) {
        if (i % 2 === 0) {
            sum += i;
        }
    }
    return sum;
}

console.log("Suma de pares de 0 a 10: " + sumOfEven(10));
console.log("Suma de pares de 0 a 100: " + sumOfEven(100));

// EJERCICIO 13
console.log("\nEJERCICIO 13: Funcion evensAndOdds");
console.log("-".repeat(40));

function evensAndOdds(n) {
    let countEven = 0;
    let countOdd = 0;
    
    for (let i = 0; i <= n; i++) {
        if (i % 2 === 0) {
            countEven++;
        } else {
            countOdd++;
        }
    }
    
    console.log("El numero de impares son " + countOdd + ".");
    console.log("El numero de pares es " + countEven + ".");
}

evensAndOdds(100);

// EJERCICIO 14
console.log("\nEJERCICIO 14: Funcion sum con argumentos variables");
console.log("-".repeat(40));

function sum() {
    let total = 0;
    for (let i = 0; i < arguments.length; i++) {
        total += arguments[i];
    }
    return total;
}

console.log("sum(1, 2, 3): " + sum(1, 2, 3));
console.log("sum(1, 2, 3, 4): " + sum(1, 2, 3, 4));
console.log("sum(1, 2, 3, 4, 5): " + sum(1, 2, 3, 4, 5));

// EJERCICIO 15
console.log("\nEJERCICIO 15: Funcion randomUserIp");
console.log("-".repeat(40));

function randomUserIp() {
    const octet1 = Math.floor(Math.random() * 256);
    const octet2 = Math.floor(Math.random() * 256);
    const octet3 = Math.floor(Math.random() * 256);
    const octet4 = Math.floor(Math.random() * 256);
    
    return octet1 + "." + octet2 + "." + octet3 + "." + octet4;
}

console.log(randomUserIp());
console.log(randomUserIp());
console.log(randomUserIp());

// EJERCICIO 16
console.log("\nEJERCICIO 16: Funcion randomMacAddress");
console.log("-".repeat(40));

function randomMacAddress() {
    const chars = '0123456789abcdef';
    let mac = '';
    
    for (let i = 0; i < 6; i++) {
        if (i > 0) mac += ':';
        mac += chars.charAt(Math.floor(Math.random() * chars.length));
        mac += chars.charAt(Math.floor(Math.random() * chars.length));
    }
    
    return mac;
}

console.log(randomMacAddress());
console.log(randomMacAddress());
console.log(randomMacAddress());

// EJERCICIO 17
console.log("\nEJERCICIO 17: Funcion randomHexaNumberGenerator");
console.log("-".repeat(40));

function randomHexaNumberGenerator() {
    const chars = '0123456789abcdef';
    let hex = '#';
    
    for (let i = 0; i < 6; i++) {
        hex += chars.charAt(Math.floor(Math.random() * chars.length));
    }
    
    return hex;
}

console.log(randomHexaNumberGenerator());
console.log(randomHexaNumberGenerator());
console.log(randomHexaNumberGenerator());

// EJERCICIO 18
console.log("\nEJERCICIO 18: Funcion userIdGenerator");
console.log("-".repeat(40));

function userIdGenerator() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    let id = '';
    
    for (let i = 0; i < 7; i++) {
        id += chars.charAt(Math.floor(Math.random() * chars.length));
    }
    
    return id;
}

console.log(userIdGenerator());
console.log(userIdGenerator());
console.log(userIdGenerator());

console.log("\n" + "=".repeat(60));
console.log("TODOS LOS EJERCICIOS COMPLETADOS");
console.log("=".repeat(60));