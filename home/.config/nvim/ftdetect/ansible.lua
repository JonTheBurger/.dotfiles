vim.filetype.add({
  filename = {
    [".gersemirc"] = "yaml",
  },
  pattern = {
    [".*ansible.*/.*%.yml"] = { "yaml.ansible", { priority = 10 } },
    [".*ansible.*/.*%.yaml"] = { "yaml.ansible", { priority = 10 } },
    [".*inventories.*/.*%.yml"] = { "yaml.ansible", { priority = 10 } },
    [".*playbooks.*/.*%.yml"] = { "yaml.ansible", { priority = 10 } },
    [".*tasks.*/.*%.yml"] = { "yaml.ansible", { priority = 10 } },
  },
})
