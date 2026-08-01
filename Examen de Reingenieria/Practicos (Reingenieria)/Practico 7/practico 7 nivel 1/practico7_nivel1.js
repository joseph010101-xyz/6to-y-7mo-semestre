console.log("=".repeat(60));
console.log("PRACTICO 7 - NIVEL 1 - FUNCIONES");
console.log("=".repeat(60));

// EJERCICIO 1
console.log("\nEJERCICIO 1: Funcion fullName que imprime nombre completo");
console.log("-".repeat(40));

function fullName() {
    console.log("Joseph Flores Garcia");
}

fullName();

// EJERCICIO 2
console.log("\nEJERCICIO 2: Funcion fullName con parametros");
console.log("-".repeat(40));

function fullName2(firstName, lastName) {
    return firstName + " " + lastName;
}

console.log(fullName2("Joseph", "Flores Garcia"));

// EJERCICIO 3
console.log("\nEJERCICIO 3: Funcion addNumbers");
console.log("-".repeat(40));

function addNumbers(num1, num2) {
    return num1 + num2;
}

console.log(addNumbers(5, 10));
console.log(addNumbers(100, 250));

// EJERCICIO 4
console.log("\nEJERCICIO 4: Funcion areaOfRectangle");
console.log("-".repeat(40));

function areaOfRectangle(length, width) {
    return length * width;
}

console.log("Area del rectangulo (5 x 10): " + areaOfRectangle(5, 10));
console.log("Area del rectangulo (8 x 12): " + areaOfRectangle(8, 12));

// EJERCICIO 5
console.log("\nEJERCICIO 5: Funcion perimeterOfRectangle");
console.log("-".repeat(40));

function perimeterOfRectangle(length, width) {
    return 2 * (length + width);
}

console.log("Perimetro del rectangulo (5 x 10): " + perimeterOfRectangle(5, 10));
console.log("Perimetro del rectangulo (8 x 12): " + perimeterOfRectangle(8, 12));

// EJERCICIO 6
console.log("\nEJERCICIO 6: Funcion volumeOfRectPrism");
console.log("-".repeat(40));

function volumeOfRectPrism(length, width, height) {
    return length * width * height;
}

console.log("Volumen del prisma (5 x 10 x 8): " + volumeOfRectPrism(5, 10, 8));
console.log("Volumen del prisma (3 x 4 x 5): " + volumeOfRectPrism(3, 4, 5));

// EJERCICIO 7
console.log("\nEJERCICIO 7: Funcion areaOfCircle");
console.log("-".repeat(40));

function areaOfCircle(r) {
    return Math.PI * r * r;
}

console.log("Area del circulo (radio 5): " + areaOfCircle(5));
console.log("Area del circulo (radio 10): " + areaOfCircle(10));

// EJERCICIO 8
console.log("\nEJERCICIO 8: Funcion circumOfCircle");
console.log("-".repeat(40));

function circumOfCircle(r) {
    return 2 * Math.PI * r;
}

console.log("Circunferencia del circulo (radio 5): " + circumOfCircle(5));
console.log("Circunferencia del circulo (radio 10): " + circumOfCircle(10));

// EJERCICIO 9
console.log("\nEJERCICIO 9: Funcion density");
console.log("-".repeat(40));

function density(mass, volume) {
    return mass / volume;
}

console.log("Densidad (masa 100, volumen 50): " + density(100, 50));
console.log("Densidad (masa 200, volumen 25): " + density(200, 25));

// EJERCICIO 10
console.log("\nEJERCICIO 10: Funcion speed");
console.log("-".repeat(40));

function speed(distance, time) {
    return distance / time;
}

console.log("Velocidad (distancia 100, tiempo 5): " + speed(100, 5));
console.log("Velocidad (distancia 250, tiempo 10): " + speed(250, 10));

// EJERCICIO 11
console.log("\nEJERCICIO 11: Funcion weight");
console.log("-".repeat(40));

function weight(mass, gravity) {
    return mass * gravity;
}

console.log("Peso (masa 10, gravedad 9.8): " + weight(10, 9.8));
console.log("Peso (masa 50, gravedad 9.8): " + weight(50, 9.8));

// EJERCICIO 12
console.log("\nEJERCICIO 12: Funcion convertCelsiusToFahrenheit");
console.log("-".repeat(40));

function convertCelsiusToFahrenheit(celsius) {
    return (celsius * 9/5) + 32;
}

console.log("25 grados Celsius a Fahrenheit: " + convertCelsiusToFahrenheit(25));
console.log("0 grados Celsius a Fahrenheit: " + convertCelsiusToFahrenheit(0));
console.log("100 grados Celsius a Fahrenheit: " + convertCelsiusToFahrenheit(100));

// EJERCICIO 13
console.log("\nEJERCICIO 13: Funcion IMC");
console.log("-".repeat(40));

function calculateBMI(weight, height) {
    const imc = weight / (height * height);
    let category = "";
    
    if (imc < 18.5) {
        category = "Peso bajo";
    } else if (imc >= 18.5 && imc <= 24.9) {
        category = "Peso normal";
    } else if (imc >= 25 && imc <= 29.9) {
        category = "Sobrepeso";
    } else {
        category = "Obeso";
    }
    
    return "IMC: " + imc.toFixed(2) + " - " + category;
}

console.log(calculateBMI(70, 1.75));
console.log(calculateBMI(50, 1.75));
console.log(calculateBMI(90, 1.75));
console.log(calculateBMI(100, 1.75));

// EJERCICIO 14
console.log("\nEJERCICIO 14: Funcion checkSeason");
console.log("-".repeat(40));

function checkSeason(month) {
    month = month.toLowerCase();
    
    if (month === "diciembre" || month === "enero" || month === "febrero") {
        return "Verano";
    } else if (month === "marzo" || month === "abril" || month === "mayo") {
        return "Otono";
    } else if (month === "junio" || month === "julio" || month === "agosto") {
        return "Invierno";
    } else if (month === "septiembre" || month === "octubre" || month === "noviembre") {
        return "Primavera";
    } else {
        return "Mes invalido";
    }
}

console.log("Enero: " + checkSeason("enero"));
console.log("Abril: " + checkSeason("abril"));
console.log("Julio: " + checkSeason("julio"));
console.log("Octubre: " + checkSeason("octubre"));

// EJERCICIO 15
console.log("\nEJERCICIO 15: Funcion findMax");
console.log("-".repeat(40));

function findMax(a, b, c) {
    let max = a;
    
    if (b > max) {
        max = b;
    }
    
    if (c > max) {
        max = c;
    }
    
    return max;
}

console.log("findMax(0, 10, 5): " + findMax(0, 10, 5));
console.log("findMax(0, -10, -2): " + findMax(0, -10, -2));
console.log("findMax(100, 50, 75): " + findMax(100, 50, 75));

console.log("\n" + "=".repeat(60));
console.log("TODOS LOS EJERCICIOS COMPLETADOS");
console.log("=".repeat(60));