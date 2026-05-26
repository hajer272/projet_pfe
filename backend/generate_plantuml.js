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

let plantUMLDiagram = '@startuml\n';
plantUMLDiagram += '!theme plain\n'; // basic clean theme
plantUMLDiagram += 'skinparam classAttributeIconSize 0\n\n'; // use +, -, etc instead of icons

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
        
        // In PlantUML: ClassA "1" -- "many" ClassB : relationName
        let relationType = '--';
        let leftMult = '""';
        let rightMult = '""';
        
        if (attrDetails.relation === 'oneToOne') { leftMult = '"1"'; rightMult = '"1"'; }
        else if (attrDetails.relation === 'oneToMany') { leftMult = '"1"'; rightMult = '"*"'; }
        else if (attrDetails.relation === 'manyToOne') { leftMult = '"*"'; rightMult = '"1"'; }
        else if (attrDetails.relation === 'manyToMany') { leftMult = '"*"'; rightMult = '"*"'; }
        
        relations.push(`${formattedClassName} ${leftMult} ${relationType} ${rightMult} ${targetName} : ${attrName}`);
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
  plantUMLDiagram += `class ${className} {\n`;
  for (const attr of attributes) {
    plantUMLDiagram += `  ${attr}\n`;
  }
  plantUMLDiagram += `}\n\n`;
}

for (const rel of relations) {
  plantUMLDiagram += `${rel}\n`;
}

plantUMLDiagram += '@enduml\n';

console.log(plantUMLDiagram);
