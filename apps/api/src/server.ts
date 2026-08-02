import {createApp} from "./app.js";const port=Number(process.env.PORT??4300);createApp().listen(port,"127.0.0.1",()=>console.log(`StrataVault API on http://127.0.0.1:${port}`));
