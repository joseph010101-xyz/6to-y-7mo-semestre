console.log("=".repeat(60));
console.log("PRACTICO 8 - NIVEL 2 - OBJETOS COMPLEJOS");
console.log("=".repeat(60));

// Objeto users proporcionado
const users = {
    Alex: {
        email: 'alex@alex.com',
        skills: ['HTML', 'CSS', 'JavaScript'],
        age: 20,
        isLoggedIn: false,
        points: 30
    },
    Asab: {
        email: 'asab@asab.com',
        skills: ['HTML', 'CSS', 'JavaScript', 'Redux', 'MongoDB', 'Express', 'React', 'Node'],
        age: 25,
        isLoggedIn: false,
        points: 50
    },
    Brook: {
        email: 'daniel@daniel.com',
        skills: ['HTML', 'CSS', 'JavaScript', 'React', 'Redux'],
        age: 30,
        isLoggedIn: true,
        points: 50
    },
    Daniel: {
        email: 'daniel@alex.com',
        skills: ['HTML', 'CSS', 'JavaScript', 'Python'],
        age: 20,
        isLoggedIn: false,
        points: 40
    },
    John: {
        email: 'john@john.com',
        skills: ['HTML', 'CSS', 'JavaScript', 'React', 'Redux', 'Node.js'],
        age: 20,
        isLoggedIn: true,
        points: 50
    },
    Thomas: {
        email: 'thomas@thomas.com',
        skills: ['HTML', 'CSS', 'JavaScript', 'React'],
        age: 20,
        isLoggedIn: false,
        points: 40
    },
    Paul: {
        email: 'paul@paul.com',
        skills: ['HTML', 'CSS', 'JavaScript', 'MongoDB', 'Express', 'React', 'Node'],
        age: 20,
        isLoggedIn: false,
        points: 40
    }
};

// EJERCICIO 1
console.log("\nEJERCICIO 1: Persona con mas habilidades");
console.log("-".repeat(40));

let maxSkills = 0;
let personWithMostSkills = '';

for (const person in users) {
    const skillCount = users[person].skills.length;
    if (skillCount > maxSkills) {
        maxSkills = skillCount;
        personWithMostSkills = person;
    }
}

console.log("Persona con mas habilidades: " + personWithMostSkills);
console.log("Cantidad de habilidades: " + maxSkills);
console.log("Habilidades: " + users[personWithMostSkills].skills.join(', '));

// EJERCICIO 2
console.log("\nEJERCICIO 2: Contar usuarios conectados y usuarios con mas de 50 puntos");
console.log("-".repeat(40));

let loggedInCount = 0;
let moreThan50Points = 0;

for (const person in users) {
    if (users[person].isLoggedIn) {
        loggedInCount++;
    }
    if (users[person].points >= 50) {
        moreThan50Points++;
    }
}

console.log("Usuarios conectados: " + loggedInCount);
console.log("Usuarios con 50 o mas puntos: " + moreThan50Points);

// EJERCICIO 3
console.log("\nEJERCICIO 3: Desarrolladores MERN stack");
console.log("-".repeat(40));

const mernStack = ['MongoDB', 'Express', 'React', 'Node'];
const mernDevelopers = [];

for (const person in users) {
    const userSkills = users[person].skills;
    let hasMERN = true;
    
    for (let i = 0; i < mernStack.length; i++) {
        let hasSkill = false;
        for (let j = 0; j < userSkills.length; j++) {
            if (userSkills[j] === mernStack[i] || userSkills[j] === 'Node.js') {
                hasSkill = true;
                break;
            }
        }
        if (!hasSkill) {
            hasMERN = false;
            break;
        }
    }
    
    if (hasMERN) {
        mernDevelopers.push(person);
    }
}

console.log("Desarrolladores MERN stack:");
console.log(mernDevelopers);

// EJERCICIO 4
console.log("\nEJERCICIO 4: Establecer nombre sin modificar objeto original");
console.log("-".repeat(40));

const usersCopy = Object.assign({}, users);
usersCopy.Joseph = {
    email: 'joseph@joseph.com',
    skills: ['HTML', 'CSS', 'JavaScript', 'Python'],
    age: 22,
    isLoggedIn: false,
    points: 45
};

console.log("Nombre anadido: Joseph");
console.log("Objeto original users tiene Joseph: " + (users.hasOwnProperty('Joseph')));
console.log("Objeto copia usersCopy tiene Joseph: " + (usersCopy.hasOwnProperty('Joseph')));

// EJERCICIO 5
console.log("\nEJERCICIO 5: Obtener todas las claves del objeto users");
console.log("-".repeat(40));

const keys = Object.keys(users);
console.log("Claves del objeto users:");
console.log(keys);

// EJERCICIO 6
console.log("\nEJERCICIO 6: Obtener todos los valores del objeto users");
console.log("-".repeat(40));

const values = Object.values(users);
console.log("Valores del objeto users:");
console.log(values);

// EJERCICIO 7
console.log("\nEJERCICIO 7: Imprimir informacion de paises");
console.log("-".repeat(40));

const countries = {
    Bolivia: {
        capital: 'Sucre',
        population: 11673021,
        languages: ['Espanol', 'Quechua', 'Aymara']
    },
    Peru: {
        capital: 'Lima',
        population: 32971854,
        languages: ['Espanol', 'Quechua']
    },
    Argentina: {
        capital: 'Buenos Aires',
        population: 45195777,
        languages: ['Espanol']
    },
    Chile: {
        capital: 'Santiago',
        population: 19116201,
        languages: ['Espanol']
    }
};

for (const country in countries) {
    console.log("\nPais: " + country);
    console.log("  Capital: " + countries[country].capital);
    console.log("  Poblacion: " + countries[country].population.toLocaleString());
    console.log("  Idiomas: " + countries[country].languages.join(', '));
}

console.log("\n" + "=".repeat(60));
console.log("TODOS LOS EJERCICIOS COMPLETADOS");
console.log("=".repeat(60));