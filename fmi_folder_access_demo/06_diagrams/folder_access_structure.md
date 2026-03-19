```mermaid

%%{init: {'theme': 'base', 'themeVariables': {
  'background': '#0f172a',
  'primaryTextColor': '#ffffff',
  'lineColor': '#cbd5f5'
}}}%%

graph TB

L1[Service<br>???L?t?H???_?A?N?Z?X???t?^]
L2[Service Request<br>UserA ?? TargetFolder ?? Modify ??????t?^]
L3[Playbook<br>Shared Folder Access Grant Fulfilment]
L4[Skill<br>TargetFolder Access Grant Skill]
L5a[Procedure<br>???F?m?F?E???[?U?m?F?EPath?m?F?E????]
L5b[Action<br>grant_ntfs_access.ps1 / verify_ntfs_access.ps1]

L1 --> L2
L2 --> L3
L3 --> L4
L4 --> L5a
L4 --> L5b

classDef service fill:#1e40af,stroke:#93c5fd,color:#ffffff;
classDef request fill:#2563eb,stroke:#93c5fd,color:#ffffff;
classDef playbook fill:#16a34a,stroke:#86efac,color:#ffffff;
classDef skill fill:#ea580c,stroke:#fdba74,color:#ffffff;
classDef procedure fill:#7e22ce,stroke:#d8b4fe,color:#ffffff;
classDef action fill:#dc2626,stroke:#fca5a5,color:#ffffff;

class L1 service;
class L2 request;
class L3 playbook;
class L4 skill;
class L5a procedure;
class L5b action;

```
