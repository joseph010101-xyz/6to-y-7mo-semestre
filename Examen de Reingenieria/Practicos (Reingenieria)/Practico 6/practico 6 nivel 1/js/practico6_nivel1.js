// Arrays proporcionados
const countries = [
    "Albania", "Bolivia", "Canada", "Denmark", "Ethiopia",
    "Finland", "Germany", "Hungary", "Ireland", "Japan", "Kenya"
];
const webTechs = ["HTML", "CSS", "JavaScript", "React", "Redux", "Node", "MongoDB"];
const mernStack = ["MongoDB", "Express", "React", "Node"];

console.log("=".repeat(60));
console.log("PRACTICO 6 - NIVEL 1 - BUCLES");
console.log("=".repeat(60));

// EJERCICIO 1
console.log("\nEJERCICIO 1: Iterar de 0 a 10");
console.log("-".repeat(40));

console.log("Con FOR:");
for (let i = 0; i <= 10; i++) {
    console.log(i);
}

console.log("\nCon WHILE:");
let i = 0;
while (i <= 10) {
    console.log(i);
    i++;
}

console.log("\nCon DO WHILE:");
let j = 0;
do {
    console.log(j);
    j++;
} while (j <= 10);

// EJERCICIO 2
console.log("\nEJERCICIO 2: Iterar de 10 a 0");
console.log("-".repeat(40));

console.log("Con FOR:");
for (let i = 10; i >= 0; i--) {
    console.log(i);
}

console.log("\nCon WHILE:");
let k = 10;
while (k >= 0) {
    console.log(k);
    k--;
}

console.log("\nCon DO WHILE:");
let l = 10;
do {
    console.log(l);
    l--;
} while (l >= 0);

// EJERCICIO 3
console.log("\nEJERCICIO 3: Iterar de 0 a n");
console.log("-".repeat(40));
let n = 5; // Puedes cambiar este valor
console.log("Iterando de 0 a " + n + ":");
for (let i = 0; i <= n; i++) {
    console.log(i);
}

// EJERCICIO 4
console.log("\nEJERCICIO 4: Patron con #");
console.log("-".repeat(40));
for (let i = 1; i <= 7; i++) {
    console.log("#".repeat(i));
}

// EJERCICIO 5
console.log("\nEJERCICIO 5: Tabla de cuadrados");
console.log("-".repeat(40));
for (let i = 0; i <= 10; i++) {
    console.log(i + " x " + i + " = " + (i * i));
}

// EJERCICIO 6
console.log("\nEJERCICIO 6: Tabla i, i^2, i^3");
console.log("-".repeat(40));
console.log("i\ti^2\ti^3");
for (let i = 0; i <= 10; i++) {
    console.log(i + "\t" + (i ** 2) + "\t" + (i ** 3));
}

// EJERCICIO 7
console.log("\nEJERCICIO 7: Numeros pares de 0 a 100");
console.log("-".repeat(40));
for (let i = 0; i <= 100; i++) {
    if (i % 2 === 0) {
        console.log(i);
    }
}

// EJERCICIO 8
console.log("\nEJERCICIO 8: Numeros impares de 0 a 100");
console.log("-".repeat(40));
for (let i = 0; i <= 100; i++) {
    if (i % 2 !== 0) {
        console.log(i);
    }
}

// EJERCICIO 9
console.log("\nEJERCICIO 9: Numeros primos de 0 a 100");
console.log("-".repeat(40));

function esPrimo(num) {
    if (num < 2) return false;
    for (let i = 2; i <= Math.sqrt(num); i++) {
        if (num % i === 0) return false;
    }
    return true;
}

for (let i = 0; i <= 100; i++) {
    if (esPrimo(i)) {
        console.log(i);
    }
}

// EJERCICIO 10
console.log("\nEJERCICIO 10: Suma de todos los numeros de 0 a 100");
console.log("-".repeat(40));
let suma = 0;
for (let i = 0; i <= 100; i++) {
    suma += i;
}
console.log("La suma de todos los numeros de 0 a 100 es " + suma + ".");

// EJERCICIO 11
console.log("\nEJERCICIO 11: Suma de pares e impares");
console.log("-".repeat(40));
let sumaPares = 0;
let sumaImpares = 0;
for (let i = 0; i <= 100; i++) {
    if (i % 2 === 0) {
        sumaPares += i;
    } else {
        sumaImpares += i;
    }
}
console.log("La suma de todos los pares de 0 a 100 es " + sumaPares + ". Y la suma de todos los impares de 0 a 100 es " + sumaImpares + ".");

// EJERCICIO 12
console.log("\nEJERCICIO 12: Suma de pares e impares como array");
console.log("-".repeat(40));
console.log([sumaPares, sumaImpares]);

// EJERCICIO 13
console.log("\nEJERCICIO 13: Array de 5 numeros aleatorios");
console.log("-".repeat(40));
let randomArray = [];
for (let i = 0; i < 5; i++) {
    randomArray.push(Math.floor(Math.random() * 100));
}
console.log(randomArray);

// EJERCICIO 14
console.log("\nEJERCICIO 14: Array de 5 numeros aleatorios unicos");
console.log("-".repeat(40));
let uniqueRandomArray = [];
while (uniqueRandomArray.length < 5) {
    let num = Math.floor(Math.random() * 100);
    if (!uniqueRandomArray.includes(num)) {
        uniqueRandomArray.push(num);
    }
}
console.log(uniqueRandomArray);

// EJERCICIO 15
console.log("\nEJERCICIO 15: ID aleatorio de 6 caracteres");
console.log("-".repeat(40));
let caracteres = 'abcdefghijklmnopqrstuvwxyz0123456789';
let randomId = '';
for (let i = 0; i < 6; i++) {
    randomId += caracteres.charAt(Math.floor(Math.random() * caracteres.length));
}
console.log(randomId);

console.log("\n" + "=".repeat(60));
console.log("TODOS LOS EJERCICIOS COMPLETADOS");
console.log("=".repeat(60));