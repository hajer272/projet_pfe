const fs = require('fs');
const path = require('path');

const srcDir = path.join(__dirname, 'src');

function findSchemaFiles(dir, fileList = []) {
  const files = fs.readdirSync(dir);
  for (const file of files) {
    const filePath = path.join(dir, file);
    if (fs.statSync(filePath).isDirectory()) {
      findSchemaFiles(filePath, fileList);
    } else if (file === 'schema.json') {
      fileList.push(filePath);
    }
  }
  return fileList;
}

const schemaFiles = findSchemaFiles(srcDir);

let mermaidDiagram = 'classDiagram\n';
const classes = {};
const relations = [];

for (const file of schemaFiles) {
  let rawContent = fs.readFileSync(file, 'utf8');
  if (rawContent.charCodeAt(0) === 0xFEFF) {
    rawContent = rawContent.slice(1);
  }
  const content = JSON.parse(rawContent);
  const className = content.info.singularName || content.info.name;
  
  if (!className) continue;
  
  const formattedClassName = className.charAt(0).toUpperCase() + className.slice(1).replace(/-/g, '_');
  
  classes[formattedClassName] = [];
  
  for (const [attrName, attrDetails] of Object.entries(content.attributes)) {
    if (attrDetails.type === 'relation') {
      const targetModel = attrDetails.target;
      if (targetModel) {
        let targetName = targetModel.split('.').pop();
        targetName = targetName.charAt(0).toUpperCase() + targetName.slice(1).replace(/-/g, '_');
        
        let relationType = '-->'; // generic directed
        if (attrDetails.relation === 'oneToOne') relationType = '"1" -- "1"';
        else if (attrDetails.relation === 'oneToMany') relationType = '"1" -- "*"';
        else if (attrDetails.relation === 'manyToOne') relationType = '"*" -- "1"';
        else if (attrDetails.relation === 'manyToMany') relationType = '"*" -- "*"';
        
        // Add relation, avoiding duplicates by keeping a standard order if undirected, 
        // but here we just list them. We can just list directed relations for simplicity.
        relations.push(`${formattedClassName} ${relationType} ${targetName} : ${attrName}`);
      }
    } else {
      let attrType = attrDetails.type;
      if (attrType === 'media') attrType = 'File';
      if (attrType === 'component') attrType = attrDetails.component.split('.').pop();
      if (attrType === 'dynamiczone') attrType = 'DynamicZone';
      if (attrType === 'enumeration') attrType = 'Enum';
      
      classes[formattedClassName].push(`+${attrType} ${attrName}`);
    }
  }
}

for (const [className, attributes] of Object.entries(classes)) {
  mermaidDiagram += `  class ${className} {\n`;
  for (const attr of attributes) {
    mermaidDiagram += `    ${attr}\n`;
  }
  mermaidDiagram += `  }\n`;
}

for (const rel of relations) {
  mermaidDiagram += `  ${rel}\n`;
}

console.log(mermaidDiagram);
