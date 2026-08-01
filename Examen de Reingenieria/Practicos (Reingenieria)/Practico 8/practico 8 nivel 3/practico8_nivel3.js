console.log("=".repeat(60));
console.log("PRACTICO 8 - NIVEL 3 - OBJETOS AVANZADOS");
console.log("=".repeat(60));

// EJERCICIO 1
console.log("\nEJERCICIO 1: Objeto personAccount");
console.log("-".repeat(40));

const personAccount = {
    firstName: 'Joseph',
    lastName: 'Flores',
    incomes: [
        { description: 'Salario', amount: 5000 },
        { description: 'Freelance', amount: 1500 }
    ],
    expenses: [
        { description: 'Alquiler', amount: 2000 },
        { description: 'Comida', amount: 800 },
        { description: 'Transporte', amount: 300 }
    ],
    
    totalIncome: function() {
        let total = 0;
        for (let i = 0; i < this.incomes.length; i++) {
            total += this.incomes[i].amount;
        }
        return total;
    },
    
    totalExpense: function() {
        let total = 0;
        for (let i = 0; i < this.expenses.length; i++) {
            total += this.expenses[i].amount;
        }
        return total;
    },
    
    accountInfo: function() {
        return "Nombre: " + this.firstName + " " + this.lastName + 
               "\nIngresos totales: $" + this.totalIncome() + 
               "\nGastos totales: $" + this.totalExpense() + 
               "\nBalance: $" + this.accountBalance();
    },
    
    addIncome: function(description, amount) {
        this.incomes.push({ description: description, amount: amount });
    },
    
    addExpense: function(description, amount) {
        this.expenses.push({ description: description, amount: amount });
    },
    
    accountBalance: function() {
        return this.totalIncome() - this.totalExpense();
    }
};

console.log(personAccount.accountInfo());
console.log("\nAgregando nuevo ingreso...");
personAccount.addIncome('Proyecto extra', 1000);
console.log("Nuevo balance: $" + personAccount.accountBalance());

// Arrays proporcionados
const users = [
    {
        _id: "ab12ex",
        username: "Alex",
        email: "alex@alex.com",
        password: "123123",
        createdAt: "08/01/2020 9:00 AM",
        isLoggedIn: false,
    },
    {
        _id: "fg12cy",
        username: "Asab",
        email: "asab@asab.com",
        password: "123456",
        createdAt: "08/01/2020 9:30 AM",
        isLoggedIn: true,
    },
    {
        _id: "zwf8md",
        username: "Brook",
        email: "brook@brook.com",
        password: "123111",
        createdAt: "08/01/2020 9:45 AM",
        isLoggedIn: true,
    },
    {
        _id: "eefamr",
        username: "Martha",
        email: "martha@martha.com",
        password: "123222",
        createdAt: "08/01/2020 9:50 AM",
        isLoggedIn: false,
    },
    {
        _id: "ghderc",
        username: "Thomas",
        email: "thomas@thomas.com",
        password: "123333",
        createdAt: "08/01/2020 10:00 AM",
        isLoggedIn: false,
    },
];

const products = [
    {
        _id: "eedfcf",
        name: "mobile phone",
        description: "Huawei Honor",
        price: 200,
        ratings: [
            { userId: "fg12cy", rate: 5 },
            { userId: "zwf8md", rate: 4.5 },
        ],
        likes: [],
    },
    {
        _id: "aegfal",
        name: "Laptop",
        description: "MacPro: System Darwin",
        price: 2500,
        ratings: [],
        likes: ["fg12cy"],
    },
    {
        _id: "hedfcg",
        name: "TV",
        description: "Smart TV:Procaster",
        price: 400,
        ratings: [{ userId: "fg12cy", rate: 5 }],
        likes: ["fg12cy"],
    },
];

// EJERCICIO 2
console.log("\nEJERCICIO 2: Funciones signUp y signIn");
console.log("-".repeat(40));

function signUp(username, email, password) {
    // Verificar si el usuario ya existe
    for (let i = 0; i < users.length; i++) {
        if (users[i].email === email || users[i].username === username) {
            return "El usuario ya tiene una cuenta";
        }
    }
    
    // Crear nuevo usuario
    const newUser = {
        _id: generateId(),
        username: username,
        email: email,
        password: password,
        createdAt: getCurrentDateTime(),
        isLoggedIn: false
    };
    
    users.push(newUser);
    return "Usuario registrado exitosamente";
}

function signIn(username, password) {
    for (let i = 0; i < users.length; i++) {
        if (users[i].username === username && users[i].password === password) {
            users[i].isLoggedIn = true;
            return "Inicio de sesion exitoso. Bienvenido " + username;
        }
    }
    return "Usuario o contrasena incorrectos";
}

function generateId() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    let id = '';
    for (let i = 0; i < 6; i++) {
        id += chars.charAt(Math.floor(Math.random() * chars.length));
    }
    return id;
}

function getCurrentDateTime() {
    const now = new Date();
    const day = String(now.getDate()).padStart(2, '0');
    const month = String(now.getMonth() + 1).padStart(2, '0');
    const year = now.getFullYear();
    const hours = String(now.getHours()).padStart(2, '0');
    const minutes = String(now.getMinutes()).padStart(2, '0');
    const ampm = now.getHours() >= 12 ? 'PM' : 'AM';
    
    return day + "/" + month + "/" + year + " " + hours + ":" + minutes + " " + ampm;
}

console.log("\nProbando signUp:");
console.log(signUp("Joseph", "joseph@joseph.com", "123456"));
console.log(signUp("Alex", "alex@alex.com", "123123")); // Ya existe

console.log("\nProbando signIn:");
console.log(signIn("Alex", "123123"));
console.log(signIn("Alex", "wrongpass"));

// EJERCICIO 3
console.log("\nEJERCICIO 3: Funciones rateProduct y averageRating");
console.log("-".repeat(40));

function rateProduct(productId, userId, rate) {
    // Buscar el producto
    for (let i = 0; i < products.length; i++) {
        if (products[i]._id === productId) {
            // Verificar si el usuario ya califico
            for (let j = 0; j < products[i].ratings.length; j++) {
                if (products[i].ratings[j].userId === userId) {
                    return "Ya has calificado este producto";
                }
            }
            
            // Agregar calificacion
            products[i].ratings.push({ userId: userId, rate: rate });
            return "Calificacion agregada exitosamente";
        }
    }
    return "Producto no encontrado";
}

function averageRating(productId) {
    for (let i = 0; i < products.length; i++) {
        if (products[i]._id === productId) {
            if (products[i].ratings.length === 0) {
                return "Este producto no tiene calificaciones";
            }
            
            let total = 0;
            for (let j = 0; j < products[i].ratings.length; j++) {
                total += products[i].ratings[j].rate;
            }
            
            const avg = total / products[i].ratings.length;
            return "Calificacion promedio: " + avg.toFixed(2);
        }
    }
    return "Producto no encontrado";
}

console.log("\nCalificando productos:");
console.log(rateProduct("eedfcf", "ab12ex", 4));
console.log(rateProduct("aegfal", "zwf8md", 5));

console.log("\nPromedios de calificacion:");
console.log("Mobile phone - " + averageRating("eedfcf"));
console.log("Laptop - " + averageRating("aegfal"));
console.log("TV - " + averageRating("hedfcg"));

// EJERCICIO 4
console.log("\nEJERCICIO 4: Funcion likeProduct");
console.log("-".repeat(40));

function likeProduct(productId, userId) {
    for (let i = 0; i < products.length; i++) {
        if (products[i]._id === productId) {
            // Verificar si ya dio like
            let likeIndex = -1;
            for (let j = 0; j < products[i].likes.length; j++) {
                if (products[i].likes[j] === userId) {
                    likeIndex = j;
                    break;
                }
            }
            
            if (likeIndex !== -1) {
                // Ya dio like, removerlo
                products[i].likes.splice(likeIndex, 1);
                return "Like removido";
            } else {
                // No dio like, agregarlo
                products[i].likes.push(userId);
                return "Like agregado";
            }
        }
    }
    return "Producto no encontrado";
}

console.log("\nProbando likes:");
console.log("Mobile phone - " + likeProduct("eedfcf", "ab12ex"));
console.log("Mobile phone - " + likeProduct("eedfcf", "ab12ex")); // Remover like
console.log("Laptop - " + likeProduct("aegfal", "zwf8md"));

console.log("\nEstado actual de likes en productos:");
for (let i = 0; i < products.length; i++) {
    console.log(products[i].name + " - Likes: " + products[i].likes.length);
}

console.log("\n" + "=".repeat(60));
console.log("TODOS LOS EJERCICIOS COMPLETADOS");
console.log("=".repeat(60));