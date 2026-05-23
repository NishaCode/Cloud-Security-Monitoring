// Mock Data for Dashboard
const alertsData = [
    { severity: 'High', time: '10 mins ago', source: 'GuardDuty', event: 'UnauthorizedAccess:EC2/MaliciousIPCaller', resource: 'i-01234abcd', status: 'Open' },
    { severity: 'High', time: '45 mins ago', source: 'CloudTrail', event: 'ConsoleLogin (Failure)', resource: 'user/admin', status: 'Open' },
    { severity: 'Medium', time: '2 hours ago', source: 'GuardDuty', event: 'Recon:IAMUser/NetworkPortScan', resource: 'user/developer', status: 'Investigating' },
    { severity: 'Low', time: '5 hours ago', source: 'CloudTrail', event: 'PutBucketAcl', resource: 's3/prod-data-bucket', status: 'Resolved' },
    { severity: 'Medium', time: '1 day ago', source: 'CloudTrail', event: 'DeleteBucketPublicAccessBlock', resource: 's3/backup-bucket', status: 'Resolved' },
];

// Populate Table
function populateTable() {
    const tableBody = document.getElementById('alerts-table-body');
    tableBody.innerHTML = '';

    alertsData.forEach(alert => {
        const severityClass = `severity-${alert.severity.toLowerCase()}`;
        
        const row = document.createElement('tr');
        row.innerHTML = `
            <td><span class="badge-severity ${severityClass}">${alert.severity}</span></td>
            <td>${alert.time}</td>
            <td>${alert.source}</td>
            <td><strong>${alert.event}</strong></td>
            <td>${alert.resource}</td>
            <td>${alert.status}</td>
        `;
        tableBody.appendChild(row);
    });
}

// Chart.js Configuration
function initCharts() {
    // Global Chart Settings for Dark Theme
    Chart.defaults.color = '#94a3b8';
    Chart.defaults.font.family = "'Outfit', sans-serif";
    Chart.defaults.scale.grid.color = 'rgba(255, 255, 255, 0.05)';

    // Activity Trend Chart (Line)
    const ctxActivity = document.getElementById('activityChart').getContext('2d');
    
    const gradientBlue = ctxActivity.createLinearGradient(0, 0, 0, 400);
    gradientBlue.addColorStop(0, 'rgba(59, 130, 246, 0.5)');
    gradientBlue.addColorStop(1, 'rgba(59, 130, 246, 0.0)');

    const gradientRed = ctxActivity.createLinearGradient(0, 0, 0, 400);
    gradientRed.addColorStop(0, 'rgba(239, 68, 68, 0.5)');
    gradientRed.addColorStop(1, 'rgba(239, 68, 68, 0.0)');

    new Chart(ctxActivity, {
        type: 'line',
        data: {
            labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
            datasets: [
                {
                    label: 'Failed Logins',
                    data: [12, 19, 15, 25, 22, 30, 47],
                    borderColor: '#ef4444',
                    backgroundColor: gradientRed,
                    borderWidth: 2,
                    tension: 0.4,
                    fill: true,
                    pointBackgroundColor: '#0b0f19',
                    pointBorderColor: '#ef4444',
                    pointBorderWidth: 2,
                    pointRadius: 4,
                },
                {
                    label: 'GuardDuty Findings',
                    data: [5, 2, 8, 4, 7, 3, 12],
                    borderColor: '#3b82f6',
                    backgroundColor: gradientBlue,
                    borderWidth: 2,
                    tension: 0.4,
                    fill: true,
                    pointBackgroundColor: '#0b0f19',
                    pointBorderColor: '#3b82f6',
                    pointBorderWidth: 2,
                    pointRadius: 4,
                }
            ]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: {
                    position: 'top',
                    labels: { boxWidth: 12, usePointStyle: true }
                },
                tooltip: {
                    backgroundColor: 'rgba(15, 23, 42, 0.9)',
                    titleColor: '#fff',
                    bodyColor: '#cbd5e1',
                    borderColor: 'rgba(255,255,255,0.1)',
                    borderWidth: 1,
                    padding: 12,
                    boxPadding: 6
                }
            },
            scales: {
                y: { beginAtZero: true },
                x: { grid: { display: false } }
            }
        }
    });

    // Source Chart (Doughnut)
    const ctxSource = document.getElementById('sourceChart').getContext('2d');
    new Chart(ctxSource, {
        type: 'doughnut',
        data: {
            labels: ['GuardDuty', 'CloudTrail (IAM)', 'CloudTrail (S3)'],
            datasets: [{
                data: [45, 35, 20],
                backgroundColor: [
                    '#ef4444', // Red
                    '#f59e0b', // Orange
                    '#3b82f6'  // Blue
                ],
                borderWidth: 0,
                hoverOffset: 4
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            cutout: '75%',
            plugins: {
                legend: {
                    position: 'bottom',
                    labels: { padding: 20, usePointStyle: true }
                }
            }
        }
    });
}

// Initialize on Load
document.addEventListener('DOMContentLoaded', () => {
    populateTable();
    initCharts();
});
