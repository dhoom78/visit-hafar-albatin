module.exports = {
  root: true,
  parser: "@typescript-eslint/parser",
  parserOptions: {
    project: ["tsconfig.json"],
    sourceType: "module"
  },
  plugins: ["@typescript-eslint"],
  extends: ["eslint:recommended", "plugin:@typescript-eslint/recommended"],
  ignorePatterns: ["/lib/**/*"],
  rules: {
    "max-len": ["warn", { "code": 100, "ignoreStrings": true }],
    "@typescript-eslint/no-explicit-any": "off"
  }
};
