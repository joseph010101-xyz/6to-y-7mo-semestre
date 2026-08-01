// Array de países
const countries = [
    "Albania", "Bolivia", "Canada", "Denmark", "Ethiopia",
    "Finland", "Germany", "Hungary", "Ireland", "Japan", "Kenya",
    "Mongolia", "Malaysia", "Mauritania", "Macedonia", "Mexico"
];

/*// Filtrar países que terminan con "ia"
console.log("Países que terminan con 'ia':");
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
    console.log("No hay países que terminen con 'ia'");
}
*/
// Filtrar países que terminan con "ia" Y comienzan con "M" (mayúscula)
const countriesIaAndM = [];
for (let i = 0; i < countries.length; i++) {
    if ( countries[i].startsWith('M')) {
        countriesIaAndM.push(countries[i]);
    }
}

if (countriesIaAndM.length > 0) {
    console.log(countriesIaAndM);
} else {
    console.log("No hay países que cumplan ambas condiciones");
}
