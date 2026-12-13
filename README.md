# 余响唱片室 · 本周试听

[查看静态首页](https://suchen2yy.github.io/github-cicd-practice/) · [查看工作流](https://github.com/suchen2yy/github-cicd-practice/actions/workflows/deploy-pages.yml) · [查看发布分支](https://github.com/suchen2yy/github-cicd-practice/tree/gh-pages) · [前后端项目](https://github.com/suchen2yy/ci-cd-demo)

每周首页显示本期唱片、文字简介和版本号。点“进入唱片室”会跳转至 React 版的选片和座位界面。

## 推送后发生什么

1. `Hello World CI` 输出提交号、日期和目录，检查 `dist/index.html` 是否存在，并用 Node.js 22 运行语法检查和测试。
2. `ci/validate.mjs` 对照 `release.json` 检查标题、文案、版本和前端链接。构建只打包首页、版本文件与 `.nojekyll`。
3. `main` 分支通过检查后，`deploy-to-pages` 把制品写到 `gh-pages` 根目录。若 GitHub 已为新提交安排构建，工作流会等待该次发布。否则会请求构建。发布后会从公网读回提交号。拉取请求只执行检查。
4. 在[版本文件](https://suchen2yy.github.io/github-cicd-practice/version.json)中查看完整的源码提交号，与首页页脚及 Actions 记录核对。

## 本地验证

需要 Git 和 Node.js 22 或更高版本。在项目根目录运行以下命令。

```bash
npm ci
npm run lint
npm test
npm run build
```

构建输出在 `site/`。新建仓库时，待第一次产生 `gh-pages` 分支后，在 Pages 中选择从该分支的根目录发布。工作流使用 GitHub 内置令牌，无需把个人凭据写入仓库。
