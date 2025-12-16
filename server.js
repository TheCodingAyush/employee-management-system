const express = require('express');
const mysql = require('mysql2');
const cors = require('cors');

const app = express();
const PORT = 3000;

app.use(cors());
app.use(express.json());
app.use(express.static('.')); 

const db = mysql.createConnection({
  host: 'localhost',
  user: 'root',
  password: 'Ayush@2005',
  database: 'employee_management'
});

db.connect((err) => {
  if (err) {
    console.error('❌ Database connection failed:', err.message);
    process.exit(1);
  }
  console.log('✅ Connected to MySQL Database!');
});

app.get('/api/dashboard', (req, res) => {
  const queries = {
    totalEmployees: 'SELECT COUNT(*) as count FROM Employee',
    totalDepartments: 'SELECT COUNT(*) as count FROM Department',
    avgSalary: 'SELECT AVG(Salary) as avg FROM Employee',
    totalProjects: 'SELECT COUNT(*) as count FROM Project'
  };

  const results = {};
  let completed = 0;

  Object.keys(queries).forEach(key => {
    db.query(queries[key], (err, result) => {
      if (err) {
        console.error(`Error in ${key}:`, err);
        return res.status(500).json({ error: 'Database error' });
      }
      results[key] = result[0];
      completed++;

      if (completed === Object.keys(queries).length) {
        res.json(results);
      }
    });
  });
});

app.get('/api/employees', (req, res) => {
  const query = `
    SELECT e.*, d.Dept_Name 
    FROM Employee e
    LEFT JOIN Department d ON e.Dept_ID = d.Dept_ID
    ORDER BY e.Emp_ID DESC
  `;
  
  db.query(query, (err, results) => {
    if (err) {
      console.error('Error fetching employees:', err);
      return res.status(500).json({ error: 'Database error' });
    }
    res.json(results);
  });
});

app.get('/api/employees/:id', (req, res) => {
  const query = 'SELECT * FROM Employee WHERE Emp_ID = ?';
  
  db.query(query, [req.params.id], (err, results) => {
    if (err) {
      console.error('Error fetching employee:', err);
      return res.status(500).json({ error: 'Database error' });
    }
    if (results.length === 0) {
      return res.status(404).json({ error: 'Employee not found' });
    }
    res.json(results[0]);
  });
});

app.post('/api/employees', (req, res) => {
  const { Name, Gender, DOB, Dept_ID, Designation, Salary, Hire_Date } = req.body;
  
  const query = `
    INSERT INTO Employee (Name, Gender, DOB, Dept_ID, Designation, Salary, Hire_Date)
    VALUES (?, ?, ?, ?, ?, ?, ?)
  `;
  
  db.query(query, [Name, Gender, DOB, Dept_ID, Designation, Salary, Hire_Date], (err, result) => {
    if (err) {
      console.error('Error adding employee:', err);
      return res.status(500).json({ error: 'Database error' });
    }
    res.json({ message: 'Employee added successfully!', id: result.insertId });
  });
});

app.put('/api/employees/:id', (req, res) => {
  const { Name, Gender, DOB, Dept_ID, Designation, Salary, Hire_Date } = req.body;
  
  const query = `
    UPDATE Employee 
    SET Name=?, Gender=?, DOB=?, Dept_ID=?, Designation=?, Salary=?, Hire_Date=?
    WHERE Emp_ID=?
  `;
  
  db.query(query, [Name, Gender, DOB, Dept_ID, Designation, Salary, Hire_Date, req.params.id], (err) => {
    if (err) {
      console.error('Error updating employee:', err);
      return res.status(500).json({ error: 'Database error' });
    }
    res.json({ message: 'Employee updated successfully!' });
  });
});

app.delete('/api/employees/:id', (req, res) => {
  const query = 'DELETE FROM Employee WHERE Emp_ID = ?';
  
  db.query(query, [req.params.id], (err) => {
    if (err) {
      console.error('Error deleting employee:', err);
      return res.status(500).json({ error: 'Database error' });
    }
    res.json({ message: 'Employee deleted successfully!' });
  });
});

app.get('/api/departments', (req, res) => {
  const query = 'SELECT * FROM Department';
  
  db.query(query, (err, results) => {
    if (err) {
      console.error('Error fetching departments:', err);
      return res.status(500).json({ error: 'Database error' });
    }
    res.json(results);
  });
});

app.get('/api/departments/stats', (req, res) => {
  const query = `
    SELECT d.Dept_Name, COUNT(e.Emp_ID) as employeeCount, AVG(e.Salary) as avgSalary
    FROM Department d
    LEFT JOIN Employee e ON d.Dept_ID = e.Dept_ID
    GROUP BY d.Dept_ID, d.Dept_Name
  `;
  
  db.query(query, (err, results) => {
    if (err) {
      console.error('Error fetching department stats:', err);
      return res.status(500).json({ error: 'Database error' });
    }
    res.json(results);
  });
});

app.get('/api/projects', (req, res) => {
  const query = `
    SELECT p.*, d.Dept_Name 
    FROM Project p
    LEFT JOIN Department d ON p.Dept_ID = d.Dept_ID
  `;
  
  db.query(query, (err, results) => {
    if (err) {
      console.error('Error fetching projects:', err);
      return res.status(500).json({ error: 'Database error' });
    }
    res.json(results);
  });
});

app.get('/api/analytics/salary', (req, res) => {
  const query = `
    SELECT d.Dept_Name, AVG(e.Salary) as avgSalary, MIN(e.Salary) as minSalary, MAX(e.Salary) as maxSalary
    FROM Employee e
    JOIN Department d ON e.Dept_ID = d.Dept_ID
    GROUP BY d.Dept_ID, d.Dept_Name
  `;
  
  db.query(query, (err, results) => {
    if (err) {
      console.error('Error fetching salary analytics:', err);
      return res.status(500).json({ error: 'Database error' });
    }
    res.json(results);
  });
});

// Start Server
app.listen(PORT, () => {
  console.log(`🚀 Server running on http://localhost:${PORT}`);
  console.log(`📊 Dashboard: http://localhost:${PORT}/index.html`);
});