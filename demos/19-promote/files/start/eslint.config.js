import js from '@eslint/js';
import { localPlugin } from './.claude/workflow/src/lint/plugin.js';

const BROWSER_GLOBALS = Object.fromEntries(
	['document', 'window', 'fetch', 'URL', 'console'].map((name) => [name, 'readonly'])
);

const NODE_GLOBALS = Object.fromEntries(
	['process', 'console', 'URL'].map((name) => [name, 'readonly'])
);

const JEST_GLOBALS = Object.fromEntries(
	['describe', 'test', 'it', 'expect', 'beforeAll', 'afterAll', 'beforeEach', 'afterEach'].map((name) => [name, 'readonly'])
);

export default [
	{
		ignores: ['node_modules/', 'plans/*.workflow.mjs', 'plans/*.copilot.mjs']
	},
	{
		files: ['curated/**/*.js'],
		...js.configs.recommended
	},
	{
		files: ['curated/**/*.js'],
		languageOptions: {
			ecmaVersion: 'latest',
			sourceType: 'module',
			globals: BROWSER_GLOBALS
		},
		plugins: { local: localPlugin },
		rules: {
			'local/no-comments': 'error',
			'local/node-protocol-imports': 'error'
		}
	},
	{
		files: ['curated/**/*.test.js'],
		languageOptions: {
			globals: { ...NODE_GLOBALS, ...JEST_GLOBALS }
		},
		rules: {
			'local/no-comments': ['error', { jsdoc: false, eslintDirectives: false }]
		}
	}
];
