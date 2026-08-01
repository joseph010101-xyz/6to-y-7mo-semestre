// Arrays proporcionados
const countries = [
    "Albania", "Bolivia", "Canada", "Denmark", "Ethiopia",
    "Finland", "Germany", "Hungary", "Ireland", "Japan", "Kenya"
];
const webTechs = ["HTML", "CSS", "JavaScript", "React", "Redux", "Node", "MongoDB"];
const mernStack = ["MongoDB", "Express", "React", "Node"];

console.log("=".repeat(60));
console.log("PRACTICO 6 - NIVEL 2");
console.log("=".repeat(60));

// EJERCICIO 1
console.log("\nEJERCICIO 1: ID aleatorio con cualquier numero de caracteres");
console.log("-".repeat(40));

function generarIdAleatorio(longitud) {
    const caracteres = 'abcdefghijklmnopqrstuvwxyz0123456789';
    let id = '';
    for (let i = 0; i < longitud; i++) {
        id += caracteres.charAt(Math.floor(Math.random() * caracteres.length));
    }
    return id;
}

console.log(generarIdAleatorio(12));
console.log(generarIdAleatorio(24));

// EJERCICIO 2
console.log("\nEJERCICIO 2: Numero hexadecimal aleatorio");
console.log("-".repeat(40));

function generarColorHex() {
    const caracteres = '0123456789abcdef';
    let color = '#';
    for (let i = 0; i < 6; i++) {
        color += caracteres.charAt(Math.floor(Math.random() * caracteres.length));
    }
    return color;
}

console.log(generarColorHex());

// EJERCICIO 3
console.log("\nEJERCICIO 3: Numero de color RGB aleatorio");
console.log("-".repeat(40));

function generarColorRGB() {
    const r = Math.floor(Math.random() * 256);
    const g = Math.floor(Math.random() * 256);
    const b = Math.floor(Math.random() * 256);
    return "rgb(" + r + "," + g + "," + b + ")";
}

console.log(generarColorRGB());

// EJERCICIO 4
console.log("\nEJERCICIO 4: Array de paises en mayusculas");
console.log("-".repeat(40));

const countriesUpperCase = [];
for (let i = 0; i < countries.length; i++) {
    countriesUpperCase.push(countries[i].toUpperCase());
}
console.log(countriesUpperCase);

// EJERCICIO 5
console.log("\nEJERCICIO 5: Longitud de cada pais");
console.log("-".repeat(40));

const countriesLength = [];
for (let i = 0; i < countries.length; i++) {
    countriesLength.push(countries[i].length);
}
console.log(countriesLength);

// EJERCICIO 6
console.log("\nEJERCICIO 6: Array de arrays [pais, abreviatura, longitud]");
console.log("-".repeat(40));

const countriesInfo = [];
for (let i = 0; i < countries.length; i++) {
    const pais = countries[i];
    const abreviatura = pais.substring(0, 3).toUpperCase();
    const longitud = pais.length;
    countriesInfo.push([pais, abreviatura, longitud]);
}
console.log(countriesInfo);

// EJERCICIO 7
console.log("\nEJERCICIO 7: Paises que contienen 'land'");
console.log("-".repeat(40));

const countriesWithLand = [];
for (let i = 0; i < countries.length; i++) {
    if (countries[i].toLowerCase().includes('land')) {
        countriesWithLand.push(countries[i]);
    }
}

if (countriesWithLand.length > 0) {
    console.log(countriesWithLand);
} else {
    console.log("Todos estos paises no tienen la palabra land");
}

// EJERCICIO 8
console.log("\nEJERCICIO 8: Paises que terminan con 'ia'");
console.log("-".repeat(40));

const countriesEndingWithIa = [];
for (let i = 0; i < countries.length; i++) {
    if (countries[i].toLowerCase().endsWith('ia')) {
        countriesEndingWithIa.push(countries[i]);
    }
}

if (countriesEndingWithIa.length > 0) {
    console.log(countriesEndingWithIa);
} else {
    console.log("Estos paises no terminan con ia");
}

// EJERCICIO 9
console.log("\nEJERCICIO 9: Pais con mayor cantidad de caracteres");
console.log("-".repeat(40));

let paisMasLargo = countries[0];
for (let i = 1; i < countries.length; i++) {
    if (countries[i].length > paisMasLargo.length) {
        paisMasLargo = countries[i];
    }
}
console.log(paisMasLargo);

// EJERCICIO 10
console.log("\nEJERCICIO 10: Paises con 5 caracteres");
console.log("-".repeat(40));

const countriesWith5Chars = [];
for (let i = 0; i < countries.length; i++) {
    if (countries[i].length === 5) {
        countriesWith5Chars.push(countries[i]);
    }
}
console.log(countriesWith5Chars);

// EJERCICIO 11
console.log("\nEJERCICIO 11: Palabra mas larga en webTechs");
console.log("-".repeat(40));

let palabraMasLarga = webTechs[0];
for (let i = 1; i < webTechs.length; i++) {
    if (webTechs[i].length > palabraMasLarga.length) {
        palabraMasLarga = webTechs[i];
    }
}
console.log(palabraMasLarga);

// EJERCICIO 12
console.log("\nEJERCICIO 12: Array de arrays [tecnologia, longitud]");
console.log("-".repeat(40));

const webTechsInfo = [];
for (let i = 0; i < webTechs.length; i++) {
    webTechsInfo.push([webTechs[i], webTechs[i].length]);
}
console.log(webTechsInfo);

// EJERCICIO 13
console.log("\nEJERCICIO 13: Acronimo MERN");
console.log("-".repeat(40));

let acronimo = '';
for (let i = 0; i < mernStack.length; i++) {
    acronimo += mernStack[i].charAt(0);
}
console.log(acronimo);

// EJERCICIO 14
console.log("\nEJERCICIO 14: Iterar array con for");
console.log("-".repeat(40));

const fullStackTechs = ["HTML", "CSS", "JS", "React", "Redux", "Node", "Express", "MongoDB"];

console.log("Con FOR:");
for (let i = 0; i < fullStackTechs.length; i++) {
    console.log(fullStackTechs[i]);
}

console.log("\nCon FOR OF:");
for (const tech of fullStackTechs) {
    console.log(tech);
}

// EJERCICIO 15
console.log("\nEJERCICIO 15: Invertir array de frutas sin reverse()");
console.log("-".repeat(40));

const frutas = ['banana', 'orange', 'mango', 'lemon'];
const frutasInvertidas = [];

for (let i = frutas.length - 1; i >= 0; i--) {
    frutasInvertidas.push(frutas[i]);
}
console.log(frutasInvertidas);

// EJERCICIO 16
console.log("\nEJERCICIO 16: Imprimir elementos de fullStack");
console.log("-".repeat(40));

const fullStack = [
    ["HTML", "CSS", "JS", "React"],
    ["Node", "Express", "MongoDB"]
];

for (let i = 0; i < fullStack.length; i++) {
    for (let j = 0; j < fullStack[i].length; j++) {
        console.log(fullStack[i][j].toUpperCase());
    }
}

console.log("\n" + "=".repeat(60));
console.log("TODOS LOS EJERCICIOS COMPLETADOS");
console.log("=".repeat(60));