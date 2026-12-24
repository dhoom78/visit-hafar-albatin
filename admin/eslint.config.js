import js from "@eslint/js";
import tseslint from "typescript-eslint";

export default tseslint.config(
  {
    ignores: ["dist/**", "eslint.config.js", "vite.config.ts"],
  },
  js.configs.recommended,
  ...tseslint.configs.recommended,
);
