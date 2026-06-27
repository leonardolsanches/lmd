require("dotenv").config();

const express = require("express");
const cors = require("cors");
const helmet = require("helmet");
const compression = require("compression");
const morgan = require("morgan");

const db = require("./database/database");

const app = express();

app.use(cors());
app.use(helmet());
app.use(compression());
app.use(express.json({ limit: "50mb" }));
app.use(morgan("dev"));

app.get("/", async (req, res) => {

    try {

        const result = await db.query("SELECT NOW()");

        res.json({

            sistema: "LMD Family Suite",

            status: "online",

            banco: "PostgreSQL conectado",

            horario: result.rows[0].now

        });

    } catch (err) {

        res.status(500).json({

            erro: err.message

        });

    }

});

const PORT = process.env.PORT || 3010;

app.listen(PORT, () => {

    console.log("Servidor iniciado na porta " + PORT);

});
