// Arrays proporcionados
const countries = [
    "Albania", "Bolivia", "Canada", "Denmark", "Ethiopia",
    "Finland", "Germany", "Hungary", "Ireland", "Japan", 
    "Kenya", "Iceland", "Thailand", "New Zealand", "Poland"
];

const webTechs = ["HTML", "CSS", "JavaScript", "React", "Redux", "Node", "MongoDB"];
const mernStack = ["MongoDB", "Express", "React", "Node"];

console.log("=".repeat(60));
console.log("PRACTICO 6 - NIVEL 3 - MANIPULACION DE ARRAYS");
console.log("=".repeat(60));

// EJERCICIO 1
console.log("\nEJERCICIO 1: Copiar array countries (evitar mutaciones)");
console.log("-".repeat(40));

const countriesCopy = [...countries];
// Otra forma: const countriesCopy = countries.slice();

console.log("Array original:");
console.log(countries);
console.log("\nArray copiado:");
console.log(countriesCopy);
console.log("\nSon el mismo array? " + (countries === countriesCopy));

// EJERCICIO 2
console.log("\nEJERCICIO 2: Crear copia ordenada sin modificar original");
console.log("-".repeat(40));

const sortedCountries = [...countries].sort();

console.log("Array original (sin cambios):");
console.log(countries);
console.log("\nArray ordenado:");
console.log(sortedCountries);

// EJERCICIO 3
console.log("\nEJERCICIO 3: Ordenar webTechs y mernStack");
console.log("-".repeat(40));

const sortedWebTechs = [...webTechs].sort();
const sortedMernStack = [...mernStack].sort();

console.log("webTechs original:");
console.log(webTechs);
console.log("\nwebTechs ordenado:");
console.log(sortedWebTechs);

console.log("\nmernStack original:");
console.log(mernStack);
console.log("\nmernStack ordenado:");
console.log(sortedMernStack);

// EJERCICIO 4
console.log("\nEJERCICIO 4: Paises que contienen 'land'");
console.log("-".repeat(40));

const countriesWithLand = [];
for (let i = 0; i < countries.length; i++) {
    if (countries[i].toLowerCase().includes('land')) {
        countriesWithLand.push(countries[i]);
    }
}

console.log("Paises con 'land':");
console.log(countriesWithLand);

// EJERCICIO 5
console.log("\nEJERCICIO 5: Pais con mayor cantidad de caracteres");
console.log("-".repeat(40));

let longestCountry = countries[0];
for (let i = 1; i < countries.length; i++) {
    if (countries[i].length > longestCountry.length) {
        longestCountry = countries[i];
    }
}

console.log("Pais con mas caracteres: " + longestCountry);
console.log("Cantidad de caracteres: " + longestCountry.length);

// EJERCICIO 6
console.log("\nEJERCICIO 6: Paises que contienen 'land' (repetido del 4)");
console.log("-".repeat(40));

// Ya lo hicimos en el ejercicio 4
console.log("Paises con 'land':");
console.log(countriesWithLand);

// EJERCICIO 7
console.log("\nEJERCICIO 7: Paises con solo 4 caracteres");
console.log("-".repeat(40));

const fourCharCountries = [];
for (let i = 0; i < countries.length; i++) {
    if (countries[i].length === 4) {
        fourCharCountries.push(countries[i]);
    }
}

console.log("Paises con 4 caracteres:");
console.log(fourCharCountries);

// EJERCICIO 8
console.log("\nEJERCICIO 8: Paises con dos o mas palabras");
console.log("-".repeat(40));

const multiWordCountries = [];
for (let i = 0; i < countries.length; i++) {
    // Verificar si contiene espacio (indica mas de una palabra)
    if (countries[i].includes(' ')) {
        multiWordCountries.push(countries[i]);
    }
}

console.log("Paises con dos o mas palabras:");
console.log(multiWordCountries);

// EJERCICIO 9
console.log("\nEJERCICIO 9: Invertir y poner en mayusculas");
console.log("-".repeat(40));

const reversedUpperCountries = [];
for (let i = countries.length - 1; i >= 0; i--) {
    reversedUpperCountries.push(countries[i].toUpperCase());
}

console.log("Array original:");
console.log(countries);
console.log("\nArray invertido y en mayusculas:");
console.log(reversedUpperCountries);

console.log("\n" + "=".repeat(60));
console.log("TODOS LOS EJERCICIOS COMPLETADOS");
console.log("=".repeat(60));