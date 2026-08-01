console.log("=".repeat(60));
console.log("PRACTICO 8 - NIVEL 3 - OBJETOS");
console.log("=".repeat(60));

// EJERCICIO 1
console.log("\nEJERCICIO 1: Crear un objeto vacio llamado dog");
console.log("-".repeat(40));

const dog = {};
console.log("Objeto dog creado");

// EJERCICIO 2
console.log("\nEJERCICIO 2: Imprimir el objeto dog en la consola");
console.log("-".repeat(40));

console.log(dog);

// EJERCICIO 3
console.log("\nEJERCICIO 3: Anadir propiedades al objeto dog");
console.log("-".repeat(40));

dog.name = "Max";
dog.legs = 4;
dog.color = "marron";
dog.age = 3;
dog.bark = function() {
    return "woof woof";
};

console.log("Propiedades anadidas:");
console.log(dog);

// EJERCICIO 4
console.log("\nEJERCICIO 4: Obtener valores del objeto dog");
console.log("-".repeat(40));

console.log("Name: " + dog.name);
console.log("Legs: " + dog.legs);
console.log("Color: " + dog.color);
console.log("Age: " + dog.age);
console.log("Bark: " + dog.bark());

// EJERCICIO 5
console.log("\nEJERCICIO 5: Establecer nuevas propiedades: breed y getDogInfo");
console.log("-".repeat(40));

dog.breed = "Pastor Aleman";
dog.getDogInfo = function() {
    return "Nombre: " + this.name + 
           ", Raza: " + this.breed + 
           ", Color: " + this.color + 
           ", Edad: " + this.age + 
           ", Patas: " + this.legs;
};

console.log("Nuevas propiedades anadidas:");
console.log("Breed: " + dog.breed);
console.log("\nInformacion completa del perro:");
console.log(dog.getDogInfo());

console.log("\nObjeto dog completo:");
console.log(dog);

console.log("\n" + "=".repeat(60));
console.log("TODOS LOS EJERCICIOS COMPLETADOS");
console.log("=".repeat(60));
